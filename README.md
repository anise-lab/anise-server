# anise-server
Download data from sensory platforms and optionally move them to external storage.


## Setup fetching data from sensory platforms
1. Open a Terminal window and install sshpass with `sudo apt install sshpass` to automatically access sensory platforms. You can also use ssh-keygen as an alternative.

2. To generate `fetch_settings.py`:

```
cd ~/anise-server
python3 setup.py
```

3. In `fetch_setting.py`, add sensory platforms to client_list.

4. Add their password to client_password (currently they all have to have the same password).

5. Edit client_data_path to the path where data is located on the platforms (currently they all have to be the same).

6. Edit server_data_path to the path where data should be pulled to on the server.

## Setting up automatically moving data to an external drive
Create mount points for your external locations and add them to `/etc/fstab` to automatically mount them in headless mode. To do this, you will need a few things.

1. Run `df -h` to determine where your external storage device is located, e.g. `/dev/sda1`

2. Retrieve the UUID (Universal Unique Identifier) for your external storage by running `sudo blkid [LOCATION]`, e.g.

`sudo blkid /dev/sda1`

3. Copy the **UUID** and **TYPE** values into a text file or write it down

4. The default file system on Linux (e.g. Raspberry Pi OS) is ext4. If your storage is not formatted to ext4, you might to install additional packages so your storage can be mounted. For example:
- for NTFS run `sudo apt install ntfs-3g`
- for exFAT run `sudo apt install exfat-fuse exfat-utils`

5. Now we can create a mount point for your storage, e.g.

`sudo mkdir -p /mnt/HDD1`

6. Give `pi` user ownership of this folder by running

`sudo chown -R pi:pi /mnt/HDD1`

7. We now need to modify the fstab file

`sudo nano /etc/fstab`

8. Add to the bottom the following:

`UUID=[UUID] /mnt/HDD1 [TYPE] defaults,auto,users,rw,nofail,noatime 0 0`

9. Save with Ctrl+O then exit with Ctrl+X then reboot with

`sudo reboot now`

Once you log back in, the storage device should be mounted under the mount point you specified.

10. Don't forget to give everyone write permission to the drive

`sudo chmod -R 777 /mnt/HDD1/`

11. Edit ext_paths in `fetch_setting.py` to the paths where data should go on external drives. Make sure the folders specified in `ext_paths` exist as these will not be created automatically. For example, create the `Data` folder on `HDD1`. Also create an empty file in the `Data` folder which `move2ext.py` will use to validate that the external drive is mounted and add its path to ext_checks. For example:

`mkdir /mnt/HDD1/Data`

`touch /mnt/HDD1/Data/hello.check`

12. You can now add `fetch-data.py` and `move2ext.py` if you want to call it separately from `fetch-data.py` to your crontab with

`crontab -e`

then add

`0 * * * * python3 /home/pi/animal-monitor-server/fetch-data.py`

`30 23 * * * python3 /home/pi/animal-monitor-server/move2ext.py`

This will fetch data every hour and move it an available external drive at 23:30. If you'd like to move the data immediately after fetching finishes, you could connect them with &&:

`23 0 * * * python3 /home/pi/animal-monitor-server/fetch-data.py && python3 /home/pi/animal-monitor-server/move2ext.py`

13. In order to make sure the cache is cleared (i.e. files do not get stuck), it is highly recommended that you reboot the server once you insert and remove external storage. You can do this by connecting to the server via SSH and running `sudo reboot now`. Before removing external storage, you should run `umount /path/to/storage`. You don't actually have to do this manually as `move2ext.py` is set to clear the cache. Once it finished moving files across, it will unmount the storage and create an empty file called `rebootme.blah` in `/tmp`. You should then set a re-curring cronjob in `sudo crontab` which checks for `rebootme.blah` every minute. If it finds it, it will reboot the device which will clear `/tmp` and it will not run again till `rebootme.blah` is once again created by `move2ext.py`. To do this:

```
sudo crontab -e
# then add (change 'pi' to username)
* * * * * /home/pi/animal-monitor-server/rebootme.sh
```