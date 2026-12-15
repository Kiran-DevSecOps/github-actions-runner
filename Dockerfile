FROM              docker.io/redhat/ubi9
RUN               curl -L -o /etc/yum.repos.d/hashi.repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
RUN               curl -o /etc/yum.repos.d/docker.repo https://download.docker.com/linux/rhel/docker-ce.repo
RUN               dnf install libicu make terraform docker-ce-cli unzip -y
RUN               cd /tmp && curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && unzip awscliv2.zip && ./aws/install && rm -rf aws*
RUN               curl -L "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" -o /bin/kubectl && chmod +x /bin/kubectl
# NODEJS
RUN               dnf module disable nodejs -y && dnf module enable nodejs:22 -y && dnf install nodejs npm -y
# MAVEN
RUN               dnf install maven -y
# HELM
RUN               curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
# ARGOCD
RUN               curl -sSL -o /bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64 && chmod +x /bin/argocd
# TRIVY
# TRIVY
COPY --from=aquasec/trivy:0.74.0 /usr/local/bin/trivy /usr/local/bin/trivy
RUN trivy --version

RUN               useradd github
USER              github
WORKDIR           /home/github

# GITHUB ACTIONS RUNNER
ARG RUNNER_VERSION=2.338.2

RUN curl -fL -o actions-runner.tar.gz \
    https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz && \
    tar xzf actions-runner.tar.gz && \
    rm -f actions-runner.tar.gz && \
    ./bin/Runner.Listener --version

# SONAR SCANNER
RUN curl -fL -o sonar-scanner.zip \
    https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-7.1.0.4889-linux-x64.zip && \
    unzip sonar-scanner.zip && \
    rm -f sonar-scanner.zip

COPY              run.sh /
ENTRYPOINT        ["bash", "/run.sh"]
