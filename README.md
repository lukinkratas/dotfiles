# Dotfiles

## Prerequisities

  - Install [brew](https://brew.sh/) + append to PATH

  - Fill env vars into zsh/.env

  - `brew install ansible && ansible-playbook -v ansible_playbook/local_macos.yaml`

```sh
[[ -d ~/dotfiles ]] || git clone git@github.com:lukinkratas/dotfiles.git
git -C ~/dotfiles pull --ff-only
```
