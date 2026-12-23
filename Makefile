ANSIBLE_DIR := ansible_playbooks

.PHONY: help stow-% aplay-%

help:
	@echo "Available targets:"
	@echo "  stow-%   - stow target folder"
	@echo "  aplay-%  - Run target ansible playbook"
	@echo "  help     - Show this help message"


stow-%:
	stow --verbose --no-folding --target="$(HOME)" --ignore='.*\.example' $*

aplay-%:
	cd $(ANSIBLE_DIR) && ansible-playbook --verbose "$*.yml"
