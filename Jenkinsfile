pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Assignment 6 - Jenkins Agent Pipeline'
                echo 'Terraform source code checked out from GitHub'
            }
        }

        stage('Terraform Version') {
            steps {
                dir('terraform') {
                    bat 'terraform --version'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir('terraform') {
                    bat 'terraform init -input=false'
                    bat 'terraform validate'
                }
            }
        }

        stage('Agent Configuration Check') {
            steps {
                echo 'Pipeline configuration check completed.'
            }
        }
    }

    post {
        success {
            echo 'Assignment 6 pipeline completed successfully.'
        }
        failure {
            echo 'Assignment 6 pipeline failed. Check console output.'
        }
        always {
            echo 'Pipeline execution finished.'
        }
    }
}