# ROSS 仿真引擎Docker镜像构建说明

本文件夹可用于构建ROSS仿真引擎的Docker镜像。此后基于该镜像可继续构建网络仿真模型，但此文件夹不包含网络仿真模型相关内容。

本文件夹用于构建以下两个镜像：`ross-builder-base:v1`和`ross-builder:v1.2`。
其中`ross-builder`是我们需要的最终产物，`ross-builder-base`仅仅是用于构建`ross-builder`的基础镜像。

此处默认构建出的镜像的版本号分别是v1和v1.2，若需要修改，可直接在version.conf文件中修改，后文会简要介绍

## 1. 镜像介绍

### 1.1 基础镜像`ross-builder-base`介绍

该镜像的Dockerfile文件名为`Dockerfile.base`。该镜像主要包含ubuntu环境以及相关的依赖库。

该镜像的构建比较简单，但需要联网。
本质上我们基于`ubuntu:20.04`镜像，通过apt-get安装一些编译工具和依赖库。

若需编译该镜像，在**当前**目录下执行下述命令即可：

```bash
./build-image-step1.sh
```

该镜像的版本号由`version.conf`文件中的`BASE_TAG`字段决定，默认为`v1`，即构建的镜像名为`ross-builder-base:v1`。


### 1.2 最终镜像`ross-builder`介绍

该镜像的Dockerfile文件名为`Dockerfile`。该镜像的编译无需联网。该镜像将安装OpenMPI与CMake，并编译ROSS。
该镜像的版本号由`version.conf`文件中的`ROSS_TAG`字段决定，默认为`v1.2`。

该镜像依赖于上一步的镜像`ross-builder-base`，因此，在构建该镜像之前，请先构建镜像`ross-builder-base`。
其中依赖的`ross-builder-base`版本号由`version.conf`文件中的`BASE_TAG`字段决定，默认为`v1`。

要构建这个镜像，在**当前**目录下执行下述命令：
```bash
./build-image-step2.sh
```

在构建过程中，会将本文件夹内的openmpi、cmake、ROSS等源码文件复制到镜像中，并进行编译。

## 2. 镜像编译与测试

主要的流程为：先构建`ross-builder-base`镜像，再构建`ross-builder`镜像，最后创建`ross-builder`镜像的容器实例，运行测试。

1) 构建`ross-builder-base`镜像：

首先确保当前工作目录是本文件夹。在**当前**目录下执行下述命令

```bash
./build-image-step1.sh
```

这样会构建一个名为`ross-builder-base:v1`的镜像。

2) 构建`ross-builder`镜像：

在**当前**目录下执行下述命令

```bash
./build-image-step2.sh
```

这样会基于`ross-builder-base:v1`镜像构建一个名为`ross-builder:v1.2`的镜像。

3) 运行测试

在**当前**目录下运行：

```bash
./test-image.sh
```

这个命令会创建一个名为`test-ross`的容器。然后根据提示，**进入容器**之后，运行下述命令即可运行测试程序phold：

```bash
./test-ross.sh
```

如此即可运行仿真测试程序phold，运行日志会记录于容器内的`/project/test-ross.log`文件中。如有需要，可手动将其从容器拷贝到宿主机中。

我们已运行过上述测试，相关输出日志也包含在本文件夹中，位置在`test-example-output/test-ross.log`，可作为参考依据。该文件是我们在容器中运行完测试后拷贝出来的。
该测试代码运行用时14.7120秒，在日志文件第238行可见。

4) 删除容器

若需要清除刚刚创建的容器，在宿主机上运行下方命令即可：

```bash
docker stop test-ross && docker rm test-ross
```


## 3. 版本管理

两个镜像的版本在`version.conf`文件中定义，`build-image-step1.sh`、`build-image-step2.sh`、`test-image.sh`脚本均会读取这个文件，根据其中定义的变量来确定镜像版本号。
其中`BASE_TAG`变量定义了`ross-builder-base`镜像的版本号，`ROSS_TAG`变量定义了`ross-builder`镜像的版本号。


## 4. Debug镜像

为了支持后续对模型的debug，我们还编写了 `Dockerfile.valgrind` 和 `Dockerfile.valgrind.base` 两个文件，用于构建一个带有valgrind的镜像。
Valgrind是一个用于检测C/C++程序内存错误和内存泄漏的工具。

`Dockerfile.valgrind.base`是基础镜像，额外包含`gdb`，valgrind依赖gdb来运行。
`Dockerfile.valgrind`是带有valgrind的镜像，基于基础镜像`Dockerfile.valgrind.base`，额外包含valgrind。

与前文类似，先运行下述命令构建基础镜像：
```bash
./build-image-step1-valgrind.sh
```

再运行下述命令构建带有valgrind的镜像：
```bash
./build-image-step2-valgrind.sh
```

其中`version.conf`文件中的`BASE_TAG_VALGRIND`和`ROSS_TAG_VALGRIND`分别定义了基础镜像和带有valgrind的镜像的版本号。

注意在后续开发时，如果改动了镜像版本号，注意二次确认`./build-image-step1-valgrind.sh`和`./build-image-step2-valgrind.sh`的文件内容中的镜像版本号是否正确。


## 4. 继续编译网络仿真模型

构建并测试`ross-builder`镜像后，可以在这个镜像基础上，结合此前提供的网络仿真模型代码，构建网络仿真模型的镜像，此处不再赘述。

## 5. 依赖的 ROSS 源码（git submodule）

本仓库通过 git submodule 引用 ROSS 源码（`ROSS/`，指向 https://github.com/asia-lab-sustech/ROSS.git 的 v8.0.0，即 `ROSS-org/ROSS` v8.0.0 的镜像）。克隆时请使用：

```bash
git clone --recursive https://github.com/network-digital-twin/ross-builder-docker.git
```

若已克隆但子模块目录为空，执行：

```bash
git submodule update --init --recursive
```
