FROM balrogcpp/clang_cross:latest


ARG UBUNTU_VERSION=focal
ARG DEBIAN_FRONTEND=noninteractive
ARG CONTEXT_HOME=/var/build
ARG GIT_SHA
ENV GIT_SHA_SHORT=${GIT_SHA}
WORKDIR ${CONTEXT_HOME}


# cmake ninja
ARG CMAKE_VERSION=4.5.2
ARG NINJA_VERSION=1.13.2
RUN mkdir -p /etc/apt/keyrings && curl -fsSL "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0xE1DF1F24" -o /etc/apt/keyrings/git-core-ppa.asc \
    && . /etc/os-release && echo "deb [signed-by=/etc/apt/keyrings/git-core-ppa.asc] https://ppa.launchpadcontent.net/git-core/ppa/ubuntu/ ${UBUNTU_CODENAME} main" > /etc/apt/sources.list.d/git-core-ppa.list \
    && apt-get update \
    && apt-get -y install --no-install-recommends git strip-nondeterminism \
    && apt-get clean \
    && git config --global http.postBuffer 1048576000 \
    && git config --global https.postBuffer 1048576000 \
    && cd /tmp \
    && curl -fsSL -O https://github.com/ninja-build/ninja/releases/download/v${NINJA_VERSION}/ninja-linux.zip \
    && unzip -q /tmp/ninja-linux.zip -d /usr/local/bin && rm ninja-linux.zip \
    && curl -fsSL -O https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-Linux-x86_64.sh \
    && sh cmake-${CMAKE_VERSION}-Linux-x86_64.sh --skip-license --prefix=/usr/local && rm cmake-${CMAKE_VERSION}-Linux-x86_64.sh


COPY ./Source ./Source
COPY ./External ./External
COPY ./CMakeLists.txt ./CMakeLists.txt
COPY ./CMake ./CMake


# linux x86_64
RUN apt-get update \
    && apt-get -y install --no-install-recommends libx11-dev libxrandr-dev libglew-dev \
    && apt-get clean \
    && mkdir build && cd build \
    && cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=../CMake/toolchain-clang-linux-x64.cmake -G Ninja .. \
    && cmake --build . --config Release --target package \
    && rm -rf ../Artifacts/_CPack_Packages ../External/Build ../External/Sdk ../build \
    && apt-get -y purge libx11-dev libxrandr-dev libglew-dev \
    && apt-get -y autoremove --purge \
    && apt-get clean


# windows x86_64
RUN mkdir build && cd build \
    && cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=../CMake/toolchain-clang-mingw-x64.cmake -G Ninja .. \
    && cmake --build . --config Release --target package \
    && rm -rf ../Artifacts/_CPack_Packages ../External/Build ../External/Sdk ../build


# apple x86_64
#RUN mkdir build && cd build \
#    && cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=../CMake/toolchain-clang-osxcross-x64.cmake -G Ninja .. \
#    && cmake --build . --config Release --target package \
#    && rm -rf ../Artifacts/_CPack_Packages ../External/Build ../External/Sdk ../build


# android aarch64
ARG ANDROID_CMD_VERSION=15859902
ARG ANDROID_JAVA_MAJOR=17
ENV ANDROID_HOME=/usr/local/android-sdk
ENV ANDROID_SDK_ROOT=/usr/local/android-sdk
RUN apt-get update \
    && apt-get -y install --no-install-recommends openjdk-${ANDROID_JAVA_MAJOR}-jdk \
    && mkdir $ANDROID_HOME && cd $ANDROID_HOME \
    && curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMD_VERSION}_latest.zip" -o tools.zip \
    && unzip -q tools.zip && rm tools.zip \
    && yes | ./cmdline-tools/bin/sdkmanager --licenses --sdk_root=$ANDROID_HOME > /dev/null \
    && cd ${CONTEXT_HOME} && mkdir build && cd build \
    && cmake -DCMAKE_BUILD_TYPE=Release -DNO_DEPS=ON -DCMAKE_TOOLCHAIN_FILE=../CMake/toolchain-clang-linux-x64.cmake -G Ninja .. \
    && cmake --build . --config Release --target Gradle \
    && cmake --build . --config Release --target GradleClear \
    && rm -rf build ../External/Build ../External/Sdk /root/.android /root/.gradle $ANDROID_HOME \
    && apt-get -y purge openjdk-${ANDROID_JAVA_MAJOR}-jdk \
    && apt-get -y autoremove --purge \
    && apt-get clean
