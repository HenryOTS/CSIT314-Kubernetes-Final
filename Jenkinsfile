pipeline {
    agent any

    options {
        skipDefaultCheckout()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build and Test') {
            steps {
                sh 'chmod +x mvnw'
                sh './mvnw clean package'
            }
        }

        stage('Archive JAR') {
            steps {
                archiveArtifacts artifacts: 'target/*.jar'
            }
        }

        stage('Upload to Nexus') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASS'
                )]) {
                    sh '''
                        cat > nexus-settings.xml <<'EOF'
<settings>
    <servers>
        <server>
            <id>nexus</id>
            <username>${env.NEXUS_USER}</username>
            <password>${env.NEXUS_PASS}</password>
        </server>
    </servers>
</settings>
EOF

                        ./mvnw deploy:deploy-file \
                        -s nexus-settings.xml \
                        -Dfile=target/spring-boot-complete-0.0.1-SNAPSHOT.jar \
                        -DpomFile=pom.xml \
                        -DrepositoryId=nexus \
                        -Durl=http://nexus:8081/repository/maven-snapshots/
                    '''
                }
            }
        }
    }
}
