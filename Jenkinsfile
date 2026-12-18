pipeline {
    agent any

    environment {
        PROXMOX_HOST = credentials('PROXMOX_HOST')
        PROXMOX_ISO_DIR = '/var/lib/vz/template/iso'
        ISO_CACHE = '/var/cache/catukos/ubuntu-26.04.iso'
        OUTPUT_ISO = 'catukos-26.04-amd64.iso'
    }

    stages {
        stage('Build CatukOS ISO') {
            steps {
                sh '''
                    chmod +x scripts/build.sh
                    ./scripts/build.sh
                '''
            }
        }

        stage('Deploy ISO to Proxmox') {
            steps {
                sh '''
                    echo "Mengirim ${OUTPUT_ISO} ke Proxmox..."
                    scp -o StrictHostKeyChecking=no "${OUTPUT_ISO}" "root@${PROXMOX_HOST}:${PROXMOX_ISO_DIR}/"
                    echo "Deploy selesai! Cek di storage local Proxmox."
                '''
            }
        }
    }

    post {
        always {
            sh 'rm -rf iso-work "${OUTPUT_ISO}"'
        }
    }
}
