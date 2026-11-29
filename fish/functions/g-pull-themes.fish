function g-pull-themes -d "Download themes for fish and kitty and …"
  git clone --depth=1 --single-branch -b main git@github.com:mattmc3/themepak.fish.git ~/.config/fish/themepath.fish.git
  ln -sfn themepath.fish.git/themes ~/.config/fish/themes

  wget https://raw.githubusercontent.com/dandavison/delta/main/themes.gitconfig -O ~/.config/delta/themes.gitconfig


  brew install --cask \
    font-iosevka \
    font-iosevka-slab \
    font-iosevka-ss07 \
    font-iosevka-ss08 \
    font-iosevka-ss14 \
    font-iosevka-nerd-font \
    font-iosevka-term-nerd-font \
    font-iosevka-term-slab-nerd-font \
    font-victor-mono \
    font-jetbrains-mono \
    font-fira-code \
    font-monaspace \
    font-commit-mono \
    font-geist-mono

end
