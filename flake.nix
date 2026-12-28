{
  description = "Pinned sources of the zsh and tmux plugins";

  inputs = {
    zsh-autosuggestions = { url = "github:zsh-users/zsh-autosuggestions/master"; flake = false; };
    zsh-syntax-highlighting = { url = "github:zsh-users/zsh-syntax-highlighting/master"; flake = false; };
    tmux-resurrect = { url = "github:tmux-plugins/tmux-resurrect/master"; flake = false; };
    tmux-continuum = { url = "github:tmux-plugins/tmux-continuum/master"; flake = false; };
  };

  outputs = _: { };
}
