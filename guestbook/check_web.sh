
#!/bin/bash

cd ~/devops/guestbook || exit 1

docker compose up -d --scale web=3

while true
do
    count=$(docker ps --format "{{.Names}}" | grep -c '^guestbook-web-[0-9][0-9]*$')

    echo "현재 실행 중인 web 컨테이너: $count 개"

    if [ "$count" -lt 3 ]; then
        echo "web 컨테이너가 부족하여 복구합니다."
        docker compose up -d --scale web=3
    fi

    sleep 5
done
