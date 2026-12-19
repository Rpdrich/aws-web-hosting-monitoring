pipeline {
    agent any

    parameters {
        choice(
            name: 'ENVIRONMENT',
            choices: ['DEV', 'TEST', 'PROD'],
            description: 'Select deployment environment'
        )
        string(
            name: 'PROJECT_NAME',
            defaultValue: 'AWS-Web-Hosting',
            description: 'Enter project name'
        )
    }

    environment {
        PROJECT_OWNER = 'DevOps-Team'
        BUILD_TOOL = 'Jenkins'
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Source code is available in Jenkins workspace'
                echo "Project: ${params.PROJECT_NAME}"
            }
        }

        stage('Project Validation') {
            steps {
                sh '''
                    set -e
                    test -f README.md
                    test -d cloudwatch
                    test -d ec2
                    test -d s3-backup
                    test -d docs
                    test -f jenkins-docker-demo/Dockerfile
                    test -f jenkins-docker-demo/index.html
                    echo "All project checks passed!"
                '''
            }
        }

        stage('Environment Details') {
            steps {
                echo "Selected Environment: ${params.ENVIRONMENT}"
                echo "Project Name: ${params.PROJECT_NAME}"
                echo "Project Owner: ${PROJECT_OWNER}"
                echo "Build Tool: ${BUILD_TOOL}"
            }
        }

        stage('Credentials Test') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-real-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh '''
                        echo "Credentials loaded successfully!"
                        echo "Password is securely stored."
                    '''
                }
            }
        }

        stage('Docker Connectivity Test') {
            steps {
                sh '''
                    set -e
                    /Users/richa/.docker/bin/docker --version
                    /Users/richa/.docker/bin/docker version
                    /Users/richa/.docker/bin/docker ps
                    echo "Jenkins Docker connectivity successful!"
                '''
            }
        }

        stage('Docker Image Build') {
            steps {
                sh '''
                    set -e
                    export PATH="/Users/richa/.docker/bin:/Applications/Docker.app/Contents/Resources/bin:$PATH"
                    DOCKER=/Users/richa/.docker/bin/docker

                    echo "Checking Docker Buildx..."
                    $DOCKER buildx version

                    echo "Building AMD64 Docker image..."
                    $DOCKER buildx build \
                        --platform linux/amd64 \
                        --load \
                        -t jenkins-docker-demo:${BUILD_NUMBER} \
                        -t jenkins-docker-demo:latest \
                        ./jenkins-docker-demo

                    echo "Verifying image architecture..."
                    $DOCKER image inspect \
                        --format '{{.Os}}/{{.Architecture}}' \
                        jenkins-docker-demo:${BUILD_NUMBER}

                    echo "AMD64 Docker image built successfully!"
                '''
            }
        }

        stage('Docker Hub Push') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-real-credentials',
                    usernameVariable: 'DOCKERHUB_USER',
                    passwordVariable: 'DOCKERHUB_TOKEN'
                )]) {
                    sh '''
                        set -e

                        export PATH="/Users/richa/.docker/bin:/Applications/Docker.app/Contents/Resources/bin:$PATH"

                        DOCKER=/Users/richa/.docker/bin/docker

                        echo "Logging in to Docker Hub..."

                        echo "$DOCKERHUB_TOKEN" | $DOCKER login \
                            --username "$DOCKERHUB_USER" \
                            --password-stdin

                        trap '"$DOCKER" logout >/dev/null 2>&1 || true' EXIT

                        echo "Tagging Docker images..."

                        $DOCKER tag jenkins-docker-demo:${BUILD_NUMBER} \
                            "$DOCKERHUB_USER/jenkins-docker-demo:${BUILD_NUMBER}"

                        $DOCKER tag jenkins-docker-demo:${BUILD_NUMBER} \
                            "$DOCKERHUB_USER/jenkins-docker-demo:latest"

                        echo "Pushing build image..."

                        $DOCKER push "$DOCKERHUB_USER/jenkins-docker-demo:${BUILD_NUMBER}"

                        echo "Pushing latest image..."

                        $DOCKER push "$DOCKERHUB_USER/jenkins-docker-demo:latest"

                        echo "Docker Hub push completed successfully!"
                    '''
                }
            }
        }


        stage('EC2 SSH Connection Test') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'jenkins-ec2-ssh',
                    keyFileVariable: 'EC2_SSH_KEY',
                    usernameVariable: 'EC2_SSH_USER'
                )]) {
                    sh '''
                        set -e
                        echo "Testing Jenkins SSH connection to EC2..."

                        ssh -i "$EC2_SSH_KEY" \
                            -o BatchMode=yes \
                            -o ConnectTimeout=10 \
                            -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/Users/richa/.ssh/known_hosts \
                            "$EC2_SSH_USER@13.201.185.183" \
                            'echo "Connected user: $(whoami)"; hostname'

                        echo "EC2 SSH connection successful!"
                    '''
                }
            }
        }

        stage('EC2 Deployment') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'jenkins-ec2-ssh',
                    keyFileVariable: 'EC2_SSH_KEY',
                    usernameVariable: 'EC2_SSH_USER'
                )]) {
                    sh '''
                        set -e
                        echo "Deploying build ${BUILD_NUMBER} to EC2..."
                        ssh -i "$EC2_SSH_KEY" -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/Users/richa/.ssh/known_hosts "$EC2_SSH_USER@13.201.185.183" "bash -s -- '$BUILD_NUMBER'" <<'REMOTE'
set -e

BUILD_NUMBER="$1"
IMAGE="medhakk/jenkins-docker-demo:${BUILD_NUMBER}"
HEALTH_URL="http$(printf '\072')//localhost:8080/"

PREVIOUS_IMAGE=$(sudo docker inspect --format='{{.Config.Image}}' jenkins-docker-demo-ec2 2>/dev/null || true)
echo "Previous image: ${PREVIOUS_IMAGE:-none}"

echo "Pulling image: $IMAGE"
sudo docker pull "$IMAGE"

echo "Replacing demo container..."
sudo docker rm -f jenkins-docker-demo-ec2 >/dev/null 2>&1 || true

echo "Starting new container..."
sudo docker run -d --name jenkins-docker-demo-ec2 --restart unless-stopped -p 8080:80 "$IMAGE"

check_health() {
    for attempt in 1 2 3 4 5; do
        if curl -fsS "$HEALTH_URL" >/dev/null; then
            return 0
        fi
        echo "Health check attempt $attempt failed; retrying..."
        sleep 2
    done
    return 1
}

echo "Checking new deployment..."
if ! check_health; then
    echo "Deployment failed. Rolling back..."
    sudo docker rm -f jenkins-docker-demo-ec2 >/dev/null 2>&1 || true

    if [ -n "$PREVIOUS_IMAGE" ]; then
        sudo docker run -d --name jenkins-docker-demo-ec2 --restart unless-stopped -p 8080:80 "$PREVIOUS_IMAGE"
        if check_health; then
            echo "Rollback successful: $PREVIOUS_IMAGE"
        else
            echo "Rollback health check also failed."
        fi
    else
        echo "No previous image available for rollback."
    fi

    exit 1
fi

sudo docker ps --filter name=jenkins-docker-demo-ec2
echo "EC2 deployment successful!"
REMOTE
                    '''
                }
            }
        }
        stage('Development Stage') {
            when {
                expression { params.ENVIRONMENT == 'DEV' }
            }
            steps {
                echo 'Running development checks...'
                echo 'Development environment is ready!'
            }
        }

        stage('Testing Stage') {
            when {
                expression { params.ENVIRONMENT == 'TEST' }
            }
            steps {
                echo 'Running testing checks...'
                echo 'Testing environment is ready!'
            }
        }

        stage('Production Deployment') {
            when {
                expression { params.ENVIRONMENT == 'PROD' }
            }
            steps {
                echo 'Starting production deployment simulation...'
                echo 'Production deployment simulation completed!'
            }
        }

        stage('Build Summary') {
            steps {
                echo 'AWS Web Hosting Project'
                echo "Environment: ${params.ENVIRONMENT}"
                echo 'Docker image built and pushed to Docker Hub!'
                echo 'Pipeline execution completed!'
            }
        }
    }

    post {
        success {
            echo 'PIPELINE SUCCESS!'

            emailext(
                to: 'richapriydarshi@gmail.com',
                subject: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """Your Jenkins pipeline completed successfully!

Job: ${env.JOB_NAME}
Build Number: #${env.BUILD_NUMBER}
Environment: ${params.ENVIRONMENT}
Build URL: ${env.BUILD_URL}

Your CI/CD pipeline completed successfully.
"""
            )
        }

        failure {
            echo 'PIPELINE FAILED!'

            emailext(
                to: 'richapriydarshi@gmail.com',
                subject: "FAILURE: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """Your Jenkins pipeline has failed.

Job: ${env.JOB_NAME}
Build Number: #${env.BUILD_NUMBER}
Environment: ${params.ENVIRONMENT}
Build URL: ${env.BUILD_URL}

Please check the Jenkins console output.
"""
            )
        }

        always {
            echo 'Pipeline execution finished.'
        }
    }
}
