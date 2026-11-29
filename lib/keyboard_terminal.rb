class KeyboardTerminal
  REPEAT_KEY = "\u0012"   # Ctrl+R: la terminal lo entrega como el carácter 18

  def initialize(timeout: 0.3)
    @timeout = timeout
    @enabled = STDIN.tty?                      # solo actúa con terminal real
    return unless @enabled

    @saved = `stty -g`.strip                   # [1] guardar el estado actual
    system('stty', '-icanon', '-echo')         # [2] tecla inmediata, sin eco
    at_exit { restore }                        # [3] garantía: se restaura al salir
  end

  def read
    return pause unless @enabled                       # [4] sin terminal: solo pausa
    ready = IO.select([STDIN], nil, nil, @timeout)     # [5] espera hasta 0.3 s
    return nil unless ready                            # [6] no llegó nada
    keys = STDIN.read_nonblock(256, exception: false)  # [7] vacía todo lo pendiente
    return pause unless keys.is_a?(String)
    keys.include?(REPEAT_KEY) ? :repeat : nil          # [8] traduce a intención
  end

  def restore
    return unless @enabled && @saved
    system('stty', @saved)
    @saved = nil
  end

  private

  def pause
    sleep @timeout
    nil
  end
end
