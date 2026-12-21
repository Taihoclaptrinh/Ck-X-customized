
find /usr/src/app/assets/exams -type d -path "*/*/scripts" | while read scripts_dir; do \
    exam_dir=$(dirname "$scripts_dir"); \
    cd "$exam_dir"; \
    echo "Creating tar archive of scripts in $exam_dir"; \
    if [ -d ../shared ]; then cp -R ../shared scripts/ || exit 1; fi
    tar -czf assets.tar.gz scripts/ || exit 1
    rm -rf scripts/; \
    cd - > /dev/null; \
done || exit 1

echo "Assets created"

# Start the application
node src/app.js