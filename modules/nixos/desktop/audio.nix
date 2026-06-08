# modules/nixos/desktop/audio.nix
# Audio configuration with PipeWire

{ config, pkgs, lib, ... }:

{
  # Disable PulseAudio (we use PipeWire)
  services.pulseaudio.enable = false;

  # PipeWire for audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Audio control
  environment.systemPackages = with pkgs; [
    pavucontrol
    pamixer
  ];
}
