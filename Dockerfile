
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        iverilog \
        gtkwave \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /work

COPY rtl/ ./rtl/
COPY tb/ ./tb/

RUN mkdir -p results

CMD ["sh", "-c", "\
    iverilog -g2012 -s tb_rv32i_decoder \
      -o results/decoder.vvp \
      rtl/rv32i_decoder.v tb/tb_rv32i_decoder.v && \
    vvp results/decoder.vvp && \
    iverilog -g2012 -s tb_rv32i_timing \
      -o results/timing.vvp \
      rtl/rv32i_decoder_timing.v tb/tb_rv32i_timing.v && \
    vvp results/timing.vvp"]
