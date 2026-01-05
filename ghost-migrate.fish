function ghost-migrate --argument binary_name
    if not mountpoint -q /blackarch
        set_color red
        echo "Error: Vault is not mounted! Run 'vault-on' first."
        set_color normal
        return 1
    end

    set -l full_path (which $binary_name)

    if test -z "$full_path"
        echo "Error: Tool '$binary_name' not found on system."
        return 1
    end

    echo "Ghosting $binary_name..."

    # Create ghost structure
    sudo mkdir -p /blackarch/ghosts/$binary_name/bin

    # Move binary
    sudo mv $full_path /blackarch/ghosts/$binary_name/bin/

    # Create symlink
    sudo ln -s /blackarch/ghosts/$binary_name/bin/$binary_name $full_path

    # Optional: Copy dependencies (libraries)
    set -l deps (ldd $full_path 2>/dev/null | grep -oP '/usr/lib/\S+')
    if test -n "$deps"
        sudo mkdir -p /blackarch/ghosts/$binary_name/lib
        for dep in $deps
            if not test -f /blackarch/ghosts/$binary_name/lib/(basename $dep)
                sudo cp $dep /blackarch/ghosts/$binary_name/lib/
            end
        end
    end

    set_color green
    echo "Done! $binary_name ghosted to vault."
    set_color normal
end
