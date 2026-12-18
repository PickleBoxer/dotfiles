#!/bin/sh

# Creates the work and personal SSH keys. ~/.ssh/config comes from bin/install.
# Usage: sh ssh.sh work@email.com personal@email.com
# Or via curl: curl -fsSL https://raw.githubusercontent.com/PickleBoxer/dotfiles/main/ssh.sh | sh -s work@email.com personal@email.com

WORK_EMAIL="$1"
PERSONAL_EMAIL="$2"

if [ -z "$WORK_EMAIL" ]; then
    printf "Work email (maticvertacnik account): "
    read -r WORK_EMAIL < /dev/tty
fi

if [ -z "$PERSONAL_EMAIL" ]; then
    printf "Personal email (PickleBoxer account): "
    read -r PERSONAL_EMAIL < /dev/tty
fi

if [ -z "$WORK_EMAIL" ] || [ -z "$PERSONAL_EMAIL" ]; then
    echo "Error: both email addresses are required."
    exit 1
fi

mkdir -p ~/.ssh
chmod 700 ~/.ssh

# https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key
make_key() {
    if [ -f "$1" ]; then
        echo "SSH key already exists at $1, skipping generation."
    else
        echo "Generating $1 for $2..."
        ssh-keygen -t ed25519 -C "$2" -f "$1" < /dev/tty
    fi
    # Saves the passphrase to the macOS Keychain
    ssh-add --apple-use-keychain "$1" 2>/dev/null || ssh-add "$1"
}

make_key ~/.ssh/id_ed25519 "$WORK_EMAIL"
make_key ~/.ssh/id_ed25519_personal "$PERSONAL_EMAIL"

echo ""
echo "Add each public key to its GitHub account twice, as an Authentication key and as a Signing key:"
echo "  https://github.com/settings/ssh/new"
echo ""
echo "Work (maticvertacnik):"
cat ~/.ssh/id_ed25519.pub
echo ""
echo "Personal (PickleBoxer):"
cat ~/.ssh/id_ed25519_personal.pub
echo ""
pbcopy < ~/.ssh/id_ed25519.pub 2>/dev/null && echo "Work public key copied to clipboard."
