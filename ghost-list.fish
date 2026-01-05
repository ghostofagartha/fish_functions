function ghost-list
    if not mountpoint -q /blackarch
        set_color yellow
        echo "⚠ Vault is unmounted - mounting to check..."
        set_color normal
        vault-on
    end

    if not test -d /blackarch/ghosts/
        echo "Vault directories not found."
        return
    end

    echo "Ghosted tools in vault:"

    # Collect unique tool names from both locations
    set -l tools

    # 1. Get names from /blackarch/ghosts/*/bin/
    for bin_path in /blackarch/ghosts/*/bin/*
        set -a tools (basename $bin_path)
    end

    # 2. Get names from /blackarch/bin/*
    for bin_path in /blackarch/bin/*
        set -a tools (basename $bin_path)
    end

    # Sort and get unique names to avoid double-listing
    set -l unique_tools (echo $tools | tr ' ' '\n' | sort -u)

    for tool_name in $unique_tools
        # Check if symlink exists in /usr/bin
        if test -L "/usr/bin/$tool_name"
            set_color green
            echo -n "  ✓ "
            set_color normal
            echo "$tool_name"
        else
            set_color red
            echo -n "  ✗ "
            set_color normal
            echo "$tool_name (missing symlink)"
        end
    end
end
