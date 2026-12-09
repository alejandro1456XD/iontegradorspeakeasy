pipeline {
    agent any

    environment {
        FLUTTER_BAT = 'C:\\tools\\flutter\\bin\\flutter.bat'
    }

    options {
        timestamps()
    }

    stages {
        stage('Pruebas Movil (Flutter)') {
            steps {
                dir('speakeasyMovil') {
                    bat "\"${FLUTTER_BAT}\" pub get"
                    bat "\"${FLUTTER_BAT}\" test"
                }
            }
        }
    }
}
