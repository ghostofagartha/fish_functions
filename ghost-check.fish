function ghost-check --argument binary_name
    if not mountpoint -q /blackarch
        set_color red
        echo "Vault unmounted - tool is inaccessible"
        set_color normal
        return 1
    end

    if test -L "/usr/bin/$binary_name"
        if test -f (readlink "/usr/bin/$binary_name")
            set_color green
            echo "✓ $binary_name is ghosted and accessible"
            set_color normal
            return 0
        else
            set_color red
            echo "✗ Symlink broken for $binary_name"
            set_color normal
            return 1
        end
    else
        echo "$binary_name is not ghosted"
        return 1
    end
end
