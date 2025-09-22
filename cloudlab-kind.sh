sudo apt update

# install docker
sudo apt install -y docker.io
sudo usermod -aG docker $USER

# install kind
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.30.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
kind --version

# install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl
kubectl version --client

# install docker buildx
LATEST_VERSION=$(curl -s "https://api.github.com/repos/docker/buildx/releases/latest" | grep -Po '"tag_name": "\K.*?(?=")')
TARGET_ARCH="linux-amd64"

DEST_DIR="$HOME/.docker/cli-plugins"
mkdir -p "$DEST_DIR"

echo "正在下载 Buildx ${LATEST_VERSION}..."
curl -L "https://github.com/docker/buildx/releases/download/${LATEST_VERSION}/buildx-${LATEST_VERSION}.${TARGET_ARCH}" -o "${DEST_DIR}/docker-buildx"

chmod +x "${DEST_DIR}/docker-buildx"

docker buildx version

# install helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm.sh | bash
helm version

# install go 1.23.6
wget https://go.dev/dl/go1.23.6.linux-amd64.tar.gz
sudo tar -C /usr/local -xzf go1.23.6.linux-amd64.tar.gz
cat << 'EOF' >> ~/.profile

# Go lang environment variables
export GOPATH=$HOME/go
export PATH=$PATH:/usr/local/go/bin:$GOPATH/bin
EOF
go version

# rpctest
rm -rf ~/*
mkdir go
cd go
mkdir src bin pkg
cd src
mkdir github.com
cd github.com
mkdir rpctest-project
cat << EOF >> ~/.gitconfig
[url "git@github.com:"]
    insteadOf = https://github.com/
EOF

go env -w GOPRIVATE='github.com/rpctest-project/*'
go env -w GONOPROXY='github.com/rpctest-project/*'
go env -w GONOSUMDB='github.com/rpctest-project/*'

# Optinal Python
sudo apt install -y make build-essential libssl-dev zlib1g-dev \
libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm \
libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev
curl https://pyenv.run | bash
echo 'export PYENV_ROOT="$HOME/.pyenv"' >> ~/.bashrc
echo 'command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(pyenv init -)"' >> ~/.bashrc
exec "$SHELL"

pyenv install 3.12
pyenv rehash
