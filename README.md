# Website Backup Script

`backup.sh` is a simple Bash script for website backups. It saves the website files from `/var/www` into a `.tar.gz` archive in `/backup` and sends an email report.

## Features

- Creates a `.tar.gz` archive with the date and time in the file name.
- Deletes archives older than 7 days.
- Sends an email when the backup succeeds or fails.

## Prerequisites

- Linux (tested on Debian 12 and Ubuntu 22.04)
- Bash 4 or newer
- Git (to clone the repository): `sudo apt install -y git`
- `tar` and `gzip` (installed on most systems)
- `mailutils` for email reports (optional)
- Root access (`sudo`) to read `/var/www` and write to `/backup`

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/m1fky/backup-sh.git
   ```

2. Go to the project folder:

   ```bash
   cd backup-sh
   ```

3. Make the script executable:

   ```bash
   chmod +x backup.sh
   ```

4. Install `mailutils` if you want email reports:

   ```bash
   sudo apt update
   sudo apt install -y mailutils
   ```

## Quick Start

Run the script:

```bash
sudo ./backup.sh
```

You will see a line like this:

```text
Backup OK: /backup/www_2026-11-26_12-38-24.tar.gz (4.0K)
```

## Usage

### Options

| Option | Description |
|---|---|
| `-n`, `--no-mail` | Do not send an email report |
| `-h`, `--help` | Show help and exit |

### Settings

Change the settings with environment variables:

| Variable | Default | Description |
|---|---|---|
| `SOURCE_DIR` | `/var/www` | Folder to back up |
| `BACKUP_DIR` | `/backup` | Folder for archives |
| `MAIL_TO` | `root@localhost` | Email for the report |
| `KEEP_DAYS` | `7` | Delete archives older than this number of days |

### Examples

Back up without an email:

```bash
sudo ./backup.sh --no-mail
```

Send the report to your email:

```bash
sudo MAIL_TO=admin@example.com ./backup.sh
```

Back up another folder and keep archives for 30 days:

```bash
sudo SOURCE_DIR=/etc BACKUP_DIR=/backup/etc KEEP_DAYS=30 ./backup.sh
```

Test the script without root access:

```bash
mkdir -p /tmp/test-www/site
echo "hello" > /tmp/test-www/site/index.html
SOURCE_DIR=/tmp/test-www BACKUP_DIR=/tmp/test-backup ./backup.sh --no-mail
ls /tmp/test-backup
```

### Run every night

1. Open the root crontab:

   ```bash
   sudo crontab -e
   ```

2. Add this line. The script will run every day at 03:00:

   ```text
   0 3 * * * /path/to/backup-sh/backup.sh
   ```

3. Save the file and close the editor.

### Restore files

Extract an archive to the root folder:

```bash
sudo tar -xzf /backup/www_2026-11-26_12-38-24.tar.gz -C /var
```

## Files Overview

| File | Description |
|---|---|
| `backup.sh` | The backup script |
| `README.md` | This instruction |

## Troubleshooting

**Error:**

```text
mkdir: cannot create directory '/backup': Permission denied
```

**Cause:** Your user cannot write to `/`. Only root can create `/backup`.

**Fix:** Run the script with `sudo`:

```bash
sudo ./backup.sh
```

Or choose a folder in your home directory:

```bash
BACKUP_DIR=~/backup ./backup.sh
```

## More Information

- [Cron how-to (Ubuntu)](https://help.ubuntu.com/community/CronHowto): how to run the script on a schedule
- [GNU tar manual](https://www.gnu.org/software/tar/manual/): how to work with archives
- [mailutils manual](https://mailutils.org/manual/mailutils.html): how to set up email
- [Bash reference manual](https://www.gnu.org/software/bash/manual/bash.html)

## Contributing

Do you want to suggest a change?

1. Open an [issue](https://github.com/m1fky/backup-sh/issues) and describe the problem or the idea.
2. Or fork the repository, make your change in a new branch and open a pull request.
3. Please test the script before you send a pull request:

   ```bash
   bash -n backup.sh
   SOURCE_DIR=/tmp/test-www BACKUP_DIR=/tmp/test-backup ./backup.sh --no-mail
   ```

## Contact

Mikhail Filatov, group 8PM63, Tomsk Polytechnic University.
Open an issue on GitHub if you find a bug.
