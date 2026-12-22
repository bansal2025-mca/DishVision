pipeline {
    agent any

    environment {
        IMAGE = "bansal90/dishvision"
        EC2_HOST = "16.16.219.189"
    }

    stages {
        stage('Build Image') {
            steps {
                sh 'docker build -t $IMAGE:latest .'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds',
                                 usernameVariable: 'DH_USER',
                                 passwordVariable: 'DH_PASS')]) {
                    sh '''
                        echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
                        docker push $IMAGE:latest
                    '''
                }
            }
        }

        stage('Deploy to EC2') {
            steps {
                withCredentials([string(
                credentialsId: 'groq-api-key',
                variable: 'GROQ_API_KEY'
            )]){
                sshagent(credentials: ['ec2-key']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=no ubuntu@$EC2_HOST "
                            sudo docker pull $IMAGE:latest &&
                            sudo docker rm -f dishvision-app || true &&
                            sudo docker run -d --name dishvision-app --restart unless-stopped \
                              -p 80:5000 \
<<<<<<< HEAD
                              -e GROQ_API_KEY=$YOUR_GROQ_KEY \
=======
                              -e GROQ_API_KEY=$GROQ_API_KEY \
>>>>>>> 5c19d5c (Update EC2 public IP)
                              $IMAGE:latest
                        "
                    '''
                    }
                }
            }
        }
    }
}
