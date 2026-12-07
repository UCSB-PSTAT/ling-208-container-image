FROM registry.cloud.college.ucsb.edu/ucsb/jupyter-base:latest

MAINTAINER LSIT Systems <lsitops@lsit.ucsb.edu>

USER root

RUN apt update && \
    apt install -y \
        git \
        wget \
        tcsh \
        gawk \
        tar \
        make && \
    apt-get clean

#-- Install SRILM
RUN mkdir /usr/bin/srilm
WORKDIR /usr/bin/srilm
COPY me_patch.diff .
RUN wget -q https://sjtodd.github.io/ling110/srilm-1.7.3.tar.gz && \
    tar xvf srilm-1.7.3.tar.gz && \
    # Fix SRILM path in top-level Makefile
    sed -i '1i SRILM = /usr/bin/srilm' Makefile && \
    # Inject -std=gnu89 into all Makefiles to ensure C compatibility on GCC 14+
    find . -name "Makefile*" -exec sed -i 's/CFLAGS +=/CFLAGS += -std=gnu89 /g' {} + && \
    # Apply template instantiation fix. Use -p0 because the diff paths are relative to the root.
    patch -p0 < me_patch.diff && \
    rm me_patch.diff && \
    make MAKE_PIC=yes World && \
    make cleanest

RUN mamba install -y gensim &&\
    mamba clean -afy &&\
    /usr/local/bin/fix-permissions "${CONDA_DIR}" || true

RUN pip install scikit-learn \
    pytest \
    PTable \
    nltk \
    arpa \
    morfessor

USER $NB_USER

# Set environment variables for SRILM
ENV LC_NUMERIC=C \
    PATH=$PATH:/usr/bin/srilm/bin:/usr/bin/srilm/bin/i686-m64
WORKDIR /home/jovyan
