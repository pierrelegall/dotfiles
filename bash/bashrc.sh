# Bashrc

source $HOME/.dotfiles/bash/aliases.sh

# Mise
MISE_BIN=$(command -pv mise)
if [ -x $MISE_BIN ]; then
  eval "$($MISE_BIN activate bash)"
  MISE_ENABLED=1
fi

if [ -f ~/.bashrc-local ]; then
  source ~/.bashrc-local
fi

# Config below enabled only for interactive shells
if [ $TERM = "dumb" ]; then return 0; fi
