build-react-app:
	docker build -t sandbox-systems-app-react-app -f workspaces/react-app/Dockerfile .

run-react-app:
	docker run --rm -p 3009:3000 -p 8085:8080 sandbox-react-app:workspace-root