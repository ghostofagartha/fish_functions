function home-rollback
    set p5_dev /dev/nvme0n1p5
    set mnt /mnt/vault_admin
    set date (date +%Y-%m-%d_%H-%M)

    # 1. Mount p5 root
    if not test -d $mnt
        sudo mkdir -p $mnt
    end
    sudo mount -t btrfs -o subvolid=5 $p5_dev $mnt

    # 2. List available snapshots
    echo "--- Available Home Restore Points ---"
    ls $mnt/@snapshots/ | grep home_backup
    echo ------------------------------------

    read -P "Enter the snapshot name to restore: " target

    if test -d "$mnt/@snapshots/$target"
        # 3. SAFETY SNAPSHOT: Save the current state before we move it
        echo "Creating safety snapshot of current state..."
        sudo btrfs subvolume snapshot $mnt/@home $mnt/@snapshots/home_BEFORE_ROLLBACK_$date

        # 4. ARCHIVE: Move the current home aside
        echo "Moving current @home to @home_old_$date..."
        sudo mv $mnt/@home $mnt/@home_old_$date

        # 5. RESTORE: Create a fresh @home from your chosen backup
        echo "Restoring $target..."
        sudo btrfs subvolume snapshot $mnt/@snapshots/$target $mnt/@home

        set_color green
        echo "SUCCESS: Home restored."
        set_color normal
        echo "Your previous files are safe in: @snapshots/home_BEFORE_ROLLBACK_$date"
    else
        set_color red
        echo "ERROR: Snapshot '$target' not found."
        set_color normal
    end

    # 6. Cleanup
    sudo umount $mnt
end
