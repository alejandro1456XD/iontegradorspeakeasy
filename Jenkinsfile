pipeline {
    agent any

    environment {
        FLUTTER_BAT = 'C:\\tools\\flutter\\bin\\flutter.bat'
    }

    options {
        timestamps()
    }

    stages {
        stage('Pruebas Web (Playwright)') {
            steps {
                dir('webspeakeasy}') {
                    bat 'npm ci'
                    bat 'npx playwright install chromium'
                    bat 'npx playwright test'
                }
            }
        }

        stage('Pruebas Movil (Flutter)') {
            steps {
                dir('speakeasyMovil') {
                    bat "\"${FLUTTER_BAT}\" pub get"
                    bat "\"${FLUTTER_BAT}\" test"
                }
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'webspeakeasy}/test-results/junit.xml'
            archiveArtifacts allowEmptyArchive: true, artifacts: 'webspeakeasy}/playwright-report/**'
        }
    }
}
