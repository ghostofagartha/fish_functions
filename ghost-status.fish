function ghost-status --argument tool_name
    if test -z "$tool_name"
        # Show overall status
        if mountpoint -q /blackarch
            set_color green
            echo "Vault Status: MOUNTED"
            set_color normal
            set -l count (count /blackarch/ghosts/*)
            echo "Ghosted tools accessible: $count"
        else
            set_color red
            echo "Vault Status: UNMOUNTED"
            set_color normal
            echo "All ghosted tools are currently invisible"
        end
    else
        # Check specific tool
        if test -L "/usr/bin/$tool_name"
            set -l target (readlink "/usr/bin/$tool_name")
            if string match -q '/blackarch/*' $target
                if mountpoint -q /blackarch
                    set_color green
                    echo "✓ $tool_name is ghosted and accessible"
                    set_color normal
                else
                    set_color red
                    echo "✗ $tool_name is ghosted but vault is unmounted"
                    set_color normal
                end
            else
                echo "$tool_name is a symlink but not ghosted"
            end
        else
            if test -f "/usr/bin/$tool_name"
                echo "$tool_name exists on system (not ghosted)"
            else
                echo "$tool_name not found"
            end
        end
    end
end
