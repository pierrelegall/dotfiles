# Bash profile

eval "$(mise activate bash --shims)"

if [ -f ~/.bashrc ]; then
  source ~/.bashrc
fi
