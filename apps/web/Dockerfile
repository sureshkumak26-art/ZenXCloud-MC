FROM node:22-alpine
WORKDIR /app

# Install the monorepo workspaces so Next.js resolves its workspace dependencies.
COPY package.json ./
COPY apps/web/package.json ./apps/web/package.json
COPY apps/api/package.json ./apps/api/package.json
RUN npm install

COPY . .
RUN npm run build --workspace @zenxcloud/web

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
ENV PORT=3000
EXPOSE 3000

CMD ["npm", "run", "start", "--workspace", "@zenxcloud/web"]
