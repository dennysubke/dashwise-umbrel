#!/bin/sh
set -eu
img=local/dashwise:0.5
[ "$(docker image inspect -f '{{.Config.User}}' "$img")" = node ]
export PB_ADMIN_EMAIL=admin@example.org PB_ADMIN_PASSWORD="$(openssl rand -hex 32)"
docker network create --internal suite >/dev/null
trap 'docker rm -fv dashwise jobs pocketbase >/dev/null 2>&1 || :; docker network rm suite >/dev/null' EXIT
run() {
 docker run -d --name "$1" --network suite --cap-drop ALL --security-opt=no-new-privileges -e PB_ADMIN_EMAIL -e PB_ADMIN_PASSWORD -e PB_URL=http://pocketbase:8090 -e DASHWISE_URL=http://dashwise:3000 "$img" "$2" >/dev/null
}
probe() {
 for i in $(seq 1 50); do
  if docker exec "$1" node -e "fetch('http://127.0.0.1:$2',{redirect:'manual'}).then(r=>process.exit(($3)?0:1))" >/dev/null 2>&1; then return; fi
  sleep 2
 done
 echo "Service probe failed: $1"; docker inspect -f '{{.State.Status}} {{.State.ExitCode}}' "$1"; exit 1
}
run pocketbase db
probe pocketbase 8090/api/health 'r.status===200'
run dashwise web
probe dashwise 3000/ 'r.status>=200 && r.status<400'
run jobs jobs
probe jobs 3001/ 'r.status===404 || r.status===401'
docker exec jobs node -e 'fetch("http://pocketbase:8090/api/collections/_superusers/auth-with-password",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({identity:process.env.PB_ADMIN_EMAIL,password:process.env.PB_ADMIN_PASSWORD})}).then(r=>process.exit(r.ok?0:1))'
if [ "${CAPTURE:-no}" = yes ]; then
  .venv/bin/python preview.py "$(docker inspect -f '{{.NetworkSettings.Networks.suite.IPAddress}}' dashwise)"
fi
