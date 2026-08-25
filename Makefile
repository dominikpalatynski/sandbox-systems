build-react-app:
	docker build -t sandbox-systems-app-react-app -f workspaces/react-app/Dockerfile .

run-react-app:
	docker run --rm -p 3009:3000 -p 4321:4321 -p 8085:8080 sandbox-react-app:workspace-root

build-next-app:
	docker build -t sandbox-systems-app-next-app -f workspaces/next-app/Dockerfile .

run-next-app:
	docker run --rm -p 3009:3000 -p 4321:4321 -p 8085:8080 sandbox-systems-app-next-app

build-open-mercato:
	docker build -t sandbox-systems-app-open-mercato -f workspaces/open-mercato/Dockerfile .

run-open-mercato:
	docker run --rm -p 3009:3000 -p 4321:4321 -p 8085:8080 sandbox-systems-app-open-mercato
