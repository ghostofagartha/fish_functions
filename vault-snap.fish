function vault-snap
    set p5_dev /dev/nvme0n1p5
    set mount_point /mnt/vault_tmp
    set timestamp (date +%Y-%m-%d_%H-%M)

    echo "Creating vault snapshot..."

    # Check if device exists
    if not test -b $p5_dev
        set_color red
        echo "✗ Error: Device $p5_dev not found"
        set_color normal
        return 1
    end

    # Check if already mounted, unmount if so
    if mountpoint -q $mount_point
        set_color yellow
        echo "⚠ Mount point already in use, cleaning up..."
        set_color normal
        sudo umount $mount_point 2>/dev/null
        sleep 0.5
    end

    # Create mount point
    sudo mkdir -p $mount_point

    # Mount with retry logic
    set retry_count 0
    set max_retries 3
    while test $retry_count -lt $max_retries
        sudo mount -t btrfs -o subvolid=5 $p5_dev $mount_point 2>/dev/null

        if test $status -eq 0
            break
        else
            set retry_count (math $retry_count + 1)
            if test $retry_count -lt $max_retries
                set_color yellow
                echo "⚠ Mount failed, retrying ($retry_count/$max_retries)..."
                set_color normal
                sleep 1
            end
        end
    end

    if test $retry_count -eq $max_retries
        set_color red
        echo "✗ Failed to mount $p5_dev after $max_retries attempts"
        set_color normal
        return 1
    end

    # Wait for filesystem to settle
    sleep 0.5

    # Verify @blackarch subvolume exists
    if not test -d $mount_point/@blackarch
        set_color red
        echo "✗ Error: @blackarch subvolume not found at $mount_point/@blackarch"
        set_color normal
        sudo umount $mount_point 2>/dev/null
        return 1
    end

    # Create @snapshots if it doesn't exist
    if not test -d $mount_point/@snapshots
        set_color yellow
        echo "⚠ Creating @snapshots subvolume..."
        set_color normal
        sudo btrfs subvolume create $mount_point/@snapshots
    end

    # Create the snapshot (read-only for vault)
    echo "Creating snapshot: @blackarch_backup_$timestamp"
    sudo btrfs subvolume snapshot -r $mount_point/@blackarch $mount_point/@snapshots/@blackarch_backup_$timestamp

    if test $status -eq 0
        # Get snapshot size
        set snap_size (sudo du -sh $mount_point/@snapshots/@blackarch_backup_$timestamp 2>/dev/null | awk '{print $1}')

        set_color magenta
        echo "✓ Vault snapshot created successfully (read-only)"
        echo "  Name: @blackarch_backup_$timestamp"
        echo "  Size: $snap_size"
        set_color normal
    else
        set_color red
        echo "✗ Snapshot creation failed"
        set_color normal
        sudo umount $mount_point 2>/dev/null
        return 1
    end

    # Cleanup - unmount with retry
    set retry_count 0
    while test $retry_count -lt 3
        sudo umount $mount_point 2>/dev/null
        if test $status -eq 0
            break
        else
            set retry_count (math $retry_count + 1)
            sleep 0.5
        end
    end

    if test $retry_count -eq 3
        set_color yellow
        echo "⚠ Warning: Could not unmount $mount_point (not critical)"
        set_color normal
    end
end
