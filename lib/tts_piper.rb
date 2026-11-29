require 'fileutils'


class TTSPiper
PIPER_MODEL = '/opt/piper/models/en_US-ryan-high.onnx'
CACHE_BASE = ENV['XDG_CACHE_HOME'].to_s.empty? ? File.join(Dir.home, '.cache') : ENV['XDG_CACHE_HOME']
CACHE_DIR  = File.join(CACHE_BASE, 'explainme')
WAV        = File.join(CACHE_DIR, 'last.wav')

def speak(text, wav: WAV, model: PIPER_MODEL)
  FileUtils.mkdir_p(File.dirname(wav))   # crea la carpeta si no existe

  # [1] Crear los conductores (cada uno con dos extremos)
  text_r, text_w = IO.pipe   # Ruby escribe texto -> piper lee
  raw_r,  raw_w  = IO.pipe   # piper escribe audio -> Ruby lee
  play_r, play_w = IO.pipe   # Ruby escribe audio -> paplay lee
  sox_r,  sox_w  = IO.pipe   # Ruby escribe audio -> sox lee

  # [2] Lanzar los tres procesos, cada uno conectado a su extremo
  pid_piper  = spawn('piper', '--model', model, '--output-raw',
                     in: text_r, out: raw_w, err: File::NULL)
  pid_paplay = spawn('paplay', '--rate=22050', '--format=s16ne',
                     '--channels=1', '--raw', in: play_r)
  pid_sox    = spawn('sox', '-r', '22050', '-e', 'signed', '-b', '16',
                     '-c', '1', '-t', 'raw', '-', wav, in: sox_r)

  # [3] Ruby cierra los extremos que ya no usa
  [text_r, raw_w, play_r, sox_r].each(&:close)

  # [4] Entregar el texto como dato puro
  text_w.write(text)
  text_w.close

  # [5] Lazo: copiar audio de piper hacia paplay y sox
  while (chunk = raw_r.read(4096))
    play_w.write(chunk)
    sox_w.write(chunk)
  end
ensure
  # [6] Desenergizar: cerrar todo lo que siga abierto
  [text_w, raw_r, play_w, sox_w].each { |io| io.close if io && !io.closed? }

  # [7] Leer el estado de salida de cada proceso
  { piper: pid_piper, paplay: pid_paplay, sox: pid_sox }.each do |nombre, pid|
    next unless pid
    _, estado = Process.wait2(pid)
    warn "#{nombre} falló (código #{estado.exitstatus})" unless estado.success?
  end
end

def replay(wav: WAV)
  return warn('No hay audio para repetir') unless File.exist?(wav)
  system('paplay', wav)
end
end
