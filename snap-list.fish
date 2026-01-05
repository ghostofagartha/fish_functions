function snap-list
    set p5_dev /dev/nvme0n1p5
    set mount_point /mnt/snap_list_tmp

    # Check if device exists
    if not test -b $p5_dev
        set_color red
        echo "✗ Error: Device $p5_dev not found"
        set_color normal
        return 1
    end

    # Create mount point
    sudo mkdir -p $mount_point

    # Mount
    sudo mount -t btrfs -o subvolid=5 $p5_dev $mount_point 2>/dev/null

    if test $status -ne 0
        set_color red
        echo "✗ Failed to mount $p5_dev"
        set_color normal
        return 1
    end

    sleep 0.5

    # Check if snapshots exist
    if not test -d $mount_point/@snapshots
        set_color yellow
        echo "No snapshots found"
        set_color normal
        sudo umount $mount_point 2>/dev/null
        return 0
    end

    echo ""
    set_color blue --bold
    echo "=== System Snapshots (@) ==="
    set_color normal
    for snap in $mount_point/@snapshots/@_backup_*
        if test -d $snap
            set snap_name (basename $snap)
            set snap_size (sudo du -sh $snap 2>/dev/null | awk '{print $1}')
            echo "  • $snap_name ($snap_size)"
        end
    end

    echo ""
    set_color cyan --bold
    echo "=== Home Snapshots (@home) ==="
    set_color normal
    for snap in $mount_point/@snapshots/home_backup_*
        if test -d $snap
            set snap_name (basename $snap)
            set snap_size (sudo du -sh $snap 2>/dev/null | awk '{print $1}')
            echo "  • $snap_name ($snap_size)"
        end
    end

    echo ""
    set_color magenta --bold
    echo "=== Vault Snapshots (@blackarch) ==="
    set_color normal
    for snap in $mount_point/@snapshots/@blackarch_backup_*
        if test -d $snap
            set snap_name (basename $snap)
            set snap_size (sudo du -sh $snap 2>/dev/null | awk '{print $1}')
            echo "  • $snap_name ($snap_size)"
        end
    end
    echo ""

    # Cleanup
    sudo umount $mount_point 2>/dev/null
end
