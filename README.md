# Description
Fixes Photoview timeline issues where photos are stuck in the future

# Requirement
Docker, Photoview v2.x with MariaDB/MySQL

# Usage
Edit the credentials in the script, `chmod +x`, and run it.

```
chmod +x photoview-exif-repair.sh
./photoview-exif-repair.sh
```

*Back up your database before running scripts that perform DELETE operations."*
