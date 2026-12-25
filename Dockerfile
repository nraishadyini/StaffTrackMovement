
FROM tomcat:9.0-jdk17-temurin

# Remove default Tomcat applications
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy project source files
WORKDIR /app
COPY . .

# Build application using Ant
RUN apt-get update \
    && apt-get install -y ant \
    && ant dist \
    && rm -rf /var/lib/apt/lists/*

# Deploy application to Tomcat
RUN mkdir -p /usr/local/tomcat/webapps/StaffTrackMovement \
    && cp -r /app/build/web/. /usr/local/tomcat/webapps/StaffTrackMovement/

# Use Render's assigned port
ENV PORT=10000

EXPOSE 10000

CMD ["sh", "-c", "sed -i 's/port=\"8080\"/port=\"${PORT}\"/' /usr/local/tomcat/conf/server.xml && catalina.sh run"]
