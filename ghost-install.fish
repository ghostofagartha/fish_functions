function ghost-install --argument package_name
    if not mountpoint -q /blackarch
        set_color red
        echo "Error: Vault is not mounted! Run 'vault-on' first."
        set_color normal
        return 1
    end

    if test -z "$package_name"
        set_color red
        echo "Error: Please specify a package name"
        set_color normal
        return 1
    end

    echo "Installing $package_name to vault..."

    # Install package (adjust this based on how you want to install)
    # Option 1: Regular pacman install, then ghost it
    sudo pacman -S --noconfirm $package_name

    if test $status -eq 0
        # Find the main binary (usually same name as package)
        if test -f "/usr/bin/$package_name"
            ghost-migrate $package_name
        else
            set_color yellow
            echo "Package installed but binary name differs from package name"
            echo "Manually ghost it with: ghost-migrate <binary_name>"
            set_color normal
        end
    else
        set_color red
        echo "Installation failed"
        set_color normal
        return 1
    end
end
