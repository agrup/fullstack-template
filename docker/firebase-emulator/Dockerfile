FROM node:22-slim

# Java runtime required by the Firebase emulators.
RUN apt-get update && apt-get install -y --no-install-recommends default-jre-headless curl \
    && rm -rf /var/lib/apt/lists/*

ARG FIREBASE_TOOLS_VERSION=13.31.2
RUN npm install -g firebase-tools@${FIREBASE_TOOLS_VERSION}

WORKDIR /app
COPY firebase.json .

ENV FIREBASE_PROJECT=demo-myapp
EXPOSE 9099 4000

HEALTHCHECK --interval=5s --timeout=3s --start-period=20s --retries=20 \
    CMD curl -sf http://localhost:9099 || exit 1

# A `demo-` project id guarantees the emulator never talks to a real Firebase project.
CMD ["sh", "-c", "firebase emulators:start --only auth --project ${FIREBASE_PROJECT}"]
