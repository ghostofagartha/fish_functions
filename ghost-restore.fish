function ghost-restore --argument tool_name
    if test -z "$tool_name"
        set_color red
        echo "Error: Please specify a tool name"
        set_color normal
        echo "Usage: ghost-restore <tool_name>"
        return 1
    end

    set -l symlink_path "/usr/bin/$tool_name"
    set -l vault_binary "/blackarch/bin/$tool_name"

    # Check if tool is ghosted
    if not test -L $symlink_path
        set_color red
        echo "Error: $tool_name is not ghosted (no symlink found)"
        set_color normal
        return 1
    end

    if not test -f $vault_binary
        set_color red
        echo "Error: Binary not found in vault at $vault_binary"
        set_color normal
        return 1
    end

    echo "Restoring $tool_name to system partition..."

    # Remove symlink
    sudo rm $symlink_path

    # Move binary back to /usr/bin
    sudo mv $vault_binary $symlink_path

    set_color green
    echo "✓ $tool_name restored to system partition"
    set_color normal
end
