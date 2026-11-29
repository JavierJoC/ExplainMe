require_relative "use_case"
require_relative "clipboard_x11"
require_relative "explainer_openai"
require_relative "tts_piper"
require_relative "keyboard_terminal"

module Explainme
  def self.run
    clipboard   = ClipboardX11.new
    explainer   = ExplainerOpenAI.new
    tts         = TTSPiper.new
    keyboard    = KeyboardTerminal.new #al ultimo porque altera la configuracion de la terminal

    UseCase.new(
      clipboard:clipboard,
      explainer:explainer,
      tts:tts,
      keyboard:keyboard
    ).run

  end
end

