set -euo pipefail

touch app.log error.log access.log nginx.log system.log old_app.log old_error.log

echo "INFO - Application started successfully" > app.log
echo "ERROR - Database connection failed" > error.log
echo "GET /index.html 200 OK" > access.log
echo "nginx: worker process started" > nginx.log
echo "System check OK" > system.log
echo "Old app log entry" > old_app.log
echo "Old error log entry" > old_error.log

touch -d "10 days ago" old_app.log old_error.log

touch -d "2 days ago" app.log error.log access.log

touch nginx.log system.log

echo "Logs falsos creados en $(pwd)"
ls -l

## en crontab ponemos
##0 2 * * * /home/patty/bash-practica/nivel2/cleanup_logs.sh
