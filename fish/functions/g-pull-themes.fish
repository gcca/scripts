function g-pull-themes -d "Download themes for fish and kitty and …"
  git clone --depth=1 --single-branch -b main git@github.com:mattmc3/themepak.fish.git ~/.config/fish/themepath.fish.git
  ln -sfn themepath.fish.git/themes ~/.config/fish/themes
  source (dirname (readlink -f (status filename)))/gcca-theme.fish
  for theme in atlas-ragnarok black-metal
      _gcca-theme-link-fish $theme; or return 1
  end

  wget https://raw.githubusercontent.com/dandavison/delta/main/themes.gitconfig -O ~/.config/delta/themes.gitconfig

  brew install --cask \
    font-commit-mono \
    font-fira-code \
    font-geist-mono \
    font-iosevka \
    font-iosevka-nerd-font \
    font-iosevka-slab \
    font-iosevka-ss07 \
    font-iosevka-ss08 \
    font-iosevka-ss14 \
    font-iosevka-term-nerd-font \
    font-iosevka-term-slab-nerd-font \
    font-jetbrains-mono \
    font-monaspace \
    font-victor-mono

end
