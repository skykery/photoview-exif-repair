#!/bin/bash

# ==============================================================================
# Photoview EXIF Fixer & Re-scan Trigger
# ------------------------------------------------------------------------------
# This script identifies and removes metadata with future dates from the 
# Photoview database, forcing a clean re-scan of the physical files on disk.
# Useful when photos appear at the wrong date (in the future) in the timeline.
# ==============================================================================

# --- CONFIGURATION (Modify these values) ---
DB_CONTAINER="photoview-db"        # Name of your MariaDB/MySQL container
DB_USER="photoview"                # Database username
DB_PASS="your_password_here"       # Database password
DB_NAME="photoview"                # Database name
# -------------------------------------------

echo "--------------------------------------------------------"
echo "🚀 Starting Photoview cleanup process..."
echo "--------------------------------------------------------"

# Pre-flight check: Verify if the container is running
if [ ! "$(docker ps -q -f name=$DB_CONTAINER)" ]; then
    echo "❌ Error: Container $DB_CONTAINER is not running!"
    exit 1
fi

echo "🔍 Step 1: Identifying and removing future metadata..."

# We use a temporary table to isolate affected IDs.
# This prevents accidental deletion of items without EXIF (like screenshots).
docker exec -i $DB_CONTAINER mariadb -u $DB_USER -p$DB_PASS $DB_NAME <<EOF
-- Create a temporary table with IDs where date_shot is in the future
CREATE TEMPORARY TABLE temp_ids_to_fix AS 
SELECT id FROM media_exif WHERE date_shot > NOW();

-- Delete entries from the EXIF metadata table
DELETE FROM media_exif WHERE id IN (SELECT id FROM temp_ids_to_fix);

-- Delete entries from the main Media table
-- This forces Photoview to treat the files as 'new' during the next scan
DELETE FROM media WHERE id IN (SELECT id FROM temp_ids_to_fix);

-- Clean up the temporary table
DROP TEMPORARY TABLE temp_ids_to_fix;
EOF

if [ $? -eq 0 ]; then
    echo "✅ Database cleanup completed successfully."
else
    echo "❌ An error occurred during SQL execution."
    exit 1
fi

echo ""
echo "💡 NEXT STEPS:"
echo "1. Ensure you have fixed the physical files on disk (e.g., using exiftool)."
echo "2. In the Photoview Web UI, go to Settings -> Scanner and click 'Scan All Users'."
echo "3. Your images will now appear at the correct date in the Timeline."
echo "--------------------------------------------------------"
