ARG VERSION=v1
FROM ross-builder-base:${VERSION}

# --------------------
# Build OPENMPI
# --------------------
ARG OPENMPI_CONFIGURE_OPTIONS="--prefix=/usr/local --disable-fortran"
ENV LD_LIBRARY_PATH='/usr/local/lib'

RUN mkdir /tmp/openmpi-src
# Copy openmpi source code to the container
COPY openmpi-4.1.6 /tmp/openmpi-src/openmpi-4.1.6

WORKDIR /tmp/openmpi-src/openmpi-4.1.6
RUN ./configure ${OPENMPI_CONFIGURE_OPTIONS} 
RUN make all -j16 && make install 2>&1 | tee /tmp/openmpi-src/openmpi-make-install.log
RUN rm -rf /tmp/openmpi-src/openmpi-4.1.6

# --------------------
# Build CMAKE
# --------------------
RUN mkdir /tmp/cmake-src
# Copy cmake source code to the container
COPY cmake-3.16.3-Linux-x86_64.sh /tmp/cmake-src/

WORKDIR /tmp/cmake-src
RUN chmod +x cmake-3.16.3-Linux-x86_64.sh \
      && ./cmake-3.16.3-Linux-x86_64.sh --skip-license --prefix=/usr/local 2>&1  
RUN rm cmake-3.16.3-Linux-x86_64.sh

# --------------------
# Build ROSS simulation engine and test model (PHOLD)
# --------------------
ARG WORKDIR=/project
ENV WORKDIR=${WORKDIR}
RUN mkdir ${WORKDIR}

# Copy ROSS source code to the container
COPY ROSS ${WORKDIR}/ROSS

RUN mkdir ${WORKDIR}/build-ross
WORKDIR ${WORKDIR}/build-ross
RUN cmake -DCMAKE_INSTALL_PREFIX:path=`pwd` -DCMAKE_C_COMPILER=$(which mpicc) -DCMAKE_CXX_COMPILER=$(which mpicxx) -DROSS_BUILD_MODELS=ON ../ROSS && make install
# Add a test script
RUN echo "#!/bin/bash\nmpirun -n 6 ./build-ross/models/phold/phold --sync=5 --extramem=1000 2>&1 | tee test-ross.log" > ../test-ross.sh \
      && chmod +x ../test-ross.sh


# --------------------
# ADD DEFAULT USER
# --------------------
ARG USER=mpi
ENV USER=${USER}
RUN adduser --disabled-password --gecos "" ${USER} \
      && echo "${USER}   ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

ENV USER_HOME=/home/${USER}
RUN chown -R ${USER}:${USER} ${USER_HOME}
RUN chown -R ${USER}:${USER} ${WORKDIR}

WORKDIR ${WORKDIR}
USER ${USER}

CMD ["/bin/bash"]