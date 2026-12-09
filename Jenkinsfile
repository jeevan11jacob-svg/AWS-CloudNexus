
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'jeevanjacob11/cloudnexus-app'
        EXPECTED_VERSION = '2.0'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out AWS CloudNexus source code...'

                git branch: 'main',
                    url: 'https://github.com/jeevan11jacob-svg/AWS-CloudNexus.git'
            }
        }

        stage('AWS Integration Verification') {
            steps {
                echo 'Verifying AWS connectivity through EC2 IAM Role...'

                sh '''
                    set -e

                    ansible cloudnexus-server \
                    -i /var/lib/jenkins/ansible/inventory \
                    -m command \
                    -a "/usr/local/bin/aws sts get-caller-identity"

                    echo "AWS integration verification successful!"
                '''
            }
        }

        stage('Generate Image Tag') {
            steps {
                script {
                    def commitHash = sh(
                        script: 'git rev-parse --short=7 HEAD',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = "build-${env.BUILD_NUMBER}-${commitHash}"
                }

                echo "Docker image tag: ${IMAGE_TAG}"
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building AWS CloudNexus Docker image...'

                sh '''
                    set -e

                    docker build \
                    -t ${DOCKER_IMAGE}:${IMAGE_TAG} \
                    ./application
                '''
            }
        }

        stage('Test Docker Image') {
            steps {
                echo 'Testing AWS CloudNexus Docker image...'

                sh '''
                    set -e

                    cleanup() {
                        docker rm -f cloudnexus-ci-test >/dev/null 2>&1 || true
                    }

                    trap cleanup EXIT

                    echo "Starting temporary test container..."

                    docker run -d \
                        --name cloudnexus-ci-test \
                        -p 5002:5000 \
                        ${DOCKER_IMAGE}:${IMAGE_TAG}

                    sleep 5

                    echo "Testing application health..."

                    curl -fsS http://localhost:5002/health

                    echo "Testing application version..."

                    curl -fsS http://localhost:5002/api/info \
                        | grep -Eq '"version"[[:space:]]*:[[:space:]]*"2[.]0"'

                    echo "CloudNexus application tests passed!"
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
                        set -e

                        echo "$DOCKER_TOKEN" | docker login \
                        -u "$DOCKER_USER" --password-stdin

                        docker push ${DOCKER_IMAGE}:${IMAGE_TAG}

                        docker logout
                    '''
                }
            }
        }

        stage('Deploy Candidate with Ansible') {
            steps {
                echo "Deploying candidate image ${IMAGE_TAG} on port 5004..."

                sh '''
                    set -e

                    ansible-playbook \
                    -i /var/lib/jenkins/ansible/inventory \
                    ansible/deploy-candidate.yml \
                    --extra-vars "image_tag=${IMAGE_TAG} expected_version=${EXPECTED_VERSION}"
                '''
            }
        }

        stage('Manual Production Approval') {
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input(
                        message: "Approve promotion of ${DOCKER_IMAGE}:${IMAGE_TAG} to production?",
                        ok: 'Approve Production Promotion'
                    )
                }
            }
        }

        stage('Promote Candidate to Production') {
            steps {
                echo "Promoting ${DOCKER_IMAGE}:${IMAGE_TAG} to production..."

                sh '''
                    set -e

                    ansible-playbook \
                    -i /var/lib/jenkins/ansible/inventory \
                    ansible/promote-candidate.yml
                '''
            }
        }
    }

    post {
        success {
            echo "AWS CloudNexus CI/CD pipeline completed successfully!"
            echo "Deployed image: ${DOCKER_IMAGE}:${IMAGE_TAG}"
        }

        failure {
            echo 'AWS CloudNexus pipeline failed. Check the stage logs.'
        }

        aborted {
            echo 'AWS CloudNexus pipeline was aborted. Production promotion may not have occurred.'
        }
    }
}
