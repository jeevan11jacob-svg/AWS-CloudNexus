
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'jeevanjacob11/cloudnexus-app'
        IMAGE_TAG = 'v2'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out AWS CloudNexus source code...'

                git branch: 'main',
                    url: 'https://github.com/jeevan11jacob-svg/AWS-CloudNexus.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building AWS CloudNexus Docker image...'

                sh '''
                    docker build \
                    -t ${DOCKER_IMAGE}:${IMAGE_TAG} \
                    ./application
                '''
            }
        }

        stage('Test Docker Image') {
            steps {
                echo 'Testing Docker image...'

                sh '''
                    set -e

                    cleanup() {
                        docker rm -f cloudnexus-ci-test >/dev/null 2>&1 || true
                    }

                    trap cleanup EXIT

                    docker run -d \
                        --name cloudnexus-ci-test \
                        -p 5002:5000 \
                        ${DOCKER_IMAGE}:${IMAGE_TAG}

                    sleep 5

                    curl -f http://localhost:5002/health
                    curl -f http://localhost:5002/api/info
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_TOKEN" | docker login \
                        -u "$DOCKER_USER" --password-stdin

                        docker push ${DOCKER_IMAGE}:${IMAGE_TAG}

                        docker logout
                    '''
                }
            }
        }
    }
}
