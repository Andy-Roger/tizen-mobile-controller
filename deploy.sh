#!/bin/bash
cd ~/Desktop/mobile-controller
~/.tizen-extension-platform/server/sdktools/dotnet/dotnet build mobile-controller.sln --no-incremental \
  -p:AuthorPath=/Users/andykatsikapes/SamsungCertificate/frametv-v2/author.p12 \
  -p:AuthorPass=Goat2016! \
  -p:DistributorPath=/Users/andykatsikapes/SamsungCertificate/frametv-v2/distributor.p12 \
  -p:DistributorPass=Goat2016! && \
sdb -s 192.168.4.172:26101 shell 0 killapp org.tizen.frametvapp ; \
sdb -s 192.168.4.172:26101 install bin/Debug/tizen80/org.tizen.frametvapp-1.0.0.tpk && \
sdb -s 192.168.4.172:26101 shell 0 execute org.tizen.frametvapp
