#!/bin/bash
#PROCESS MANAGEMENT
interrupt_message() {
    echo ""
    echo "Process was interrupted..."
    if [ -d "$project_dir" ]; then
        tar -czf "${project_dir}_archive.tar.gz" "$project_dir"
        echo "Created the archive ${project_dir}_archive.tar.gz for $project_dir"
        rm -rf "$project_dir"
        echo "Interrupted folder has been deleted"
    else
        echo "Folder unavailable"
    fi
    exit 1
}
trap interrupt_message SIGINT

#DIRECTORY ARCHITECTURE


read -p "Enter Project Name: " input
project_dir="attendance_tracker_$input"

mkdir "$project_dir"
mkdir "$project_dir/Helpers" "$project_dir/reports"

cat > "$project_dir/attendance_checker.py" <<'PYTHON'
import csv
import json
import os
from datetime import datetime

def run_attendance_check():
    # 1. Load Config
    with open('Helpers/config.json', 'r') as f:
        config = json.load(f)
    
    # 2. Archive old reports.log if it exists
    if os.path.exists('reports/reports.log'):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        os.rename('reports/reports.log', f'reports/reports_{timestamp}.log.archive')

    # 3. Process Data
    with open('Helpers/assets.csv', mode='r') as f, open('reports/reports.log', 'w') as log:
        reader = csv.DictReader(f)
        total_sessions = config['total_sessions']
        
        log.write(f"--- Attendance Report Run: {datetime.now()} ---\n")
        
        for row in reader:
            name = row['Names']
            email = row['Email']
            attended = int(row['Attendance Count'])
            
            # Simple Math: (Attended / Total) * 100
            attendance_pct = (attended / total_sessions) * 100
            
            message = ""
            if attendance_pct < config['thresholds']['failure']:
                message = f"URGENT: {name}, your attendance is {attendance_pct:.1f}%. You will fail this class."
            elif attendance_pct < config['thresholds']['warning']:
                message = f"WARNING: {name}, your attendance is {attendance_pct:.1f}%. Please be careful."
            
            if message:
                if config['run_mode'] == "live":
                    log.write(f"[{datetime.now()}] ALERT SENT TO {email}: {message}\n")
                    print(f"Logged alert for {name}")
                else:
                    print(f"[DRY RUN] Email to {email}: {message}")

if __name__ == "__main__":
    run_attendance_check()
PYTHON

cat > "$project_dir/Helpers/config.json" <<'JSON'
{
    "thresholds": {
        "warning": 75,
        "failure": 50
    },
    "run_mode": "live",
    "total_sessions": 15
}
JSON

cat > "$project_dir/Helpers/assets.csv" <<'CSV'
Email,Names,Attendance Count,Absence Count
alice@example.com,Alice Johnson,14,1
bob@example.com,Bob Smith,7,8
charlie@example.com,Charlie Davis,4,11
diana@example.com,Diana Prince,15,0
CSV

cat > "$project_dir/reports/reports.log" <<'LOG'
--- Attendance Report Run: 2026-02-06 18:10:01.468726 ---
[2026-02-06 18:10:01.469363] ALERT SENT TO bob@example.com: URGENT: Bob Smith, your attendance is 46.7%. You will fail this class.
[2026-02-06 18:10:01.469424] ALERT SENT TO charlie@example.com: URGENT: Charlie Davis, your attendance is 26.7%. You will fail this class.
LOG

# DYNAMIC CONFIGURATION

read -p 'Do you want to update the thresholds? (yes/no): ' response

shopt -s nocasematch

if [[ "$response" == "yes" ]]; then
    read -p "Enter new warning threshold: " warning
    read -p "Enter new failure threshold: " failure
    sed -i "s/\"warning\": 75/\"warning\": $warning/" "$project_dir/Helpers/config.json"
    sed -i "s/\"failure\": 50/\"failure\": $failure/" "$project_dir/Helpers/config.json"
elif [[ "$response" == "no" ]]; then
    echo "Default values retained"
else
    echo "Invalid input"
fi

# ENVIRONMENT VALIDATION
echo ""
echo "Performing health check"
if command -v python3 &> /dev/null; then
    echo "Success: python3 is installed \($(python3 --version)\)"
else
    echo "Warning: python3 is not installed in the System"
fi

echo "Setup complete."



#APPLICATION DIRECTORY STRUCTURE
if [ -f "${project_dir}/attendance_checker.py" ] \
    && [ -d "${project_dir}/Helpers" ] \
    && [ -f "${project_dir}/Helpers/assets.csv" ] \
    && [ -f "${project_dir}/Helpers/config.json" ] \
    && [ -d "${project_dir}/reports" ] \
    && [ -f "${project_dir}/reports/reports.log" ]; then
    echo "This is the valid directory structure"
else
    echo "Warning!! This is an invalid directory structure" >&2
fi
