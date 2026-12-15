
pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code is available in Jenkins workspace'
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
                    test -f missing-file.txt
                '''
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

