# Rosa \*sshole PoC

A proof-of-concept for detecting the [\*sshole vulnerability](https://sshhole.com/) using
[Rosa](https://github.com/binsec/rosa).

Read the write-up: <https://kokkonisd.github.io/2026/12/10/rosa-sshole-poc>

## Installing and running the PoC

Dependencies:

- Docker (either by [Docker Desktop](https://docs.docker.com/desktop/) or
  [Docker Engine](https://docs.docker.com/engine/))

### Installing from Docker Hub

You can use the pre-built image from
[Docker Hub](https://hub.docker.com/repository/docker/plumtrie/rosa-sshole-poc/general):

```
docker pull plumtrie/rosa-sshole-poc:latest
```

You can then run a container with the image:

```
docker run -ti --rm plumtrie/rosa-sshole-poc:latest
```

### Building the image locally

If you want to build the Docker image locally, run the following from the **host machine** after
cloning this repository:

```
./build.sh
```

To run a Docker container for the PoC, run the following from the **host machine**:

```
./run.sh
```

### Running Rosa

**Inside the Docker container**, run the following to detect the vulnerability using Rosa:

```
rosa
```

You should see Rosa's status screen pop up, and Rosa should start fuzzing a vulnerable version of
OpenSSH. After a few minutes, you should see that Rosa has detected a backdoor, demonstrating the
vulnerability. You can find an input showcasing this under `rosa-out/backdoors`. Note that it might
take more or less time for Rosa to find an input triggering the vulnerability, depending on your
hardware and current load.

## Uninstalling the PoC

To fully remove the PoC, run the following from the **host machine** (after having stopped any PoC
containers):

```
docker rmi {plumtrie/,}rosa-sshole-poc:{"$(cat VERSION)",latest}
```

## Overview of the repository

- `openssh-portable/`: a vulnerable version of
  [OpenSSH](https://github.com/openssh/openssh-portable) (before the sshole fix).
- `rosa/`: a stable version of the
  [Rosa backdoor detection toolchain](https://github.com/binsec/rosa).
- `corpus/`: a basic fuzzing corpus for Rosa (containing a single file with the incorrect password
  `"test"`).
- `config.toml`: a configuration file for Rosa and the relevant OpenSSH fuzzing harness.
- `harness.patch`: a patch to an existing OpenSSH fuzzing harness, making it target password-based
  authentication.
- `Dockerfile`, `IMAGE`, `VERSION`, `build.sh`, `run.sh`: files used to build the PoC Docker image
  and run Docker containers using it.
