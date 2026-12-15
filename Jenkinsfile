

pipeline {
    agent any

    // User-selectable parameters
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

    // Environment variables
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
                echo 'Starting project validation...'

                sh '''
                    set -e

                    test -f README.md
                    test -d cloudwatch
                    test -d ec2
                    test -d s3-backup
                    test -d docs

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

        stage('Build Summary') {
            steps {
                echo 'AWS Web Hosting Project'
                echo 'Pipeline execution completed!'
            }
        }
    }

    post {
        success {
            echo 'PIPELINE SUCCESS!'
        }

        failure {
            echo 'PIPELINE FAILED!'
        }

        always {
            echo 'Pipeline execution finished.'
        }
    }
}

