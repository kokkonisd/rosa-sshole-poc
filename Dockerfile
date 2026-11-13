FROM alpine:3.24


# Install dependencies.
RUN apk add --no-cache openssh python3 python3-dev git clang lld llvm make musl-dev linux-headers \
    openssl-dev zlib-dev pkgconf perl tar build-base automake autoconf emacs-nox strace libbsd-dev \
    bash openssl-dev openssl-libs-static llvm-dev libfido2-dev libcbor-dev curl openssh-server
# Install the Rust toolchain for Rosa.
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | bash -s -- -y
ENV PATH="/root/.cargo/bin:${PATH}"

# Add a user with a normal password.
RUN ssh-keygen -A \
    && adduser -D -s /bin/sh feleena \
    && echo 'feleena:ElPaso' | chpasswd

# Add the vulnerable version of OpenSSH.
COPY openssh-portable/ /root/openssh-portable/
# Add a stable version of Rosa.
COPY rosa/ /root/rosa
# Add the harness patch (to target password-based authentication).
COPY harness.patch /root/harness.patch
# Add the Rosa configuration for fuzzing.
COPY config.toml /root/config.toml
# Add the fuzzing corpus.
COPY corpus/ /root/corpus

# Build Rosa.
WORKDIR /root/rosa
RUN cargo build --release \
    && cargo install --path crates/rosa-cli \
    && cargo clean
# Build AFL++.
WORKDIR /root/rosa/fuzzers/aflpp/aflpp
RUN make -j"$(nproc)" all
# Build OpenSSH.
WORKDIR /root/openssh-portable
RUN autoreconf \
    && AFL_LLVM_CMPLOG=1 CC=/root/rosa/fuzzers/aflpp/aflpp/afl-cc CXX=/root/rosa/fuzzers/aflpp/aflpp/afl-c++ ./configure \
    && AFL_LLVM_CMPLOG=1 make -j"$(nproc)"
# Patch and build the fuzzing harness.
WORKDIR /root/openssh-portable
RUN patch -p1 < /root/harness.patch
WORKDIR /root/openssh-portable/regress/misc/fuzz-harness
RUN make sshd_auth_session_fuzz


# Needed to have accurate colors for the ROSA toolchain binaries.
ENV COLORTERM=truecolor
WORKDIR /root
CMD ["bash"]
