
# 第一阶段：使用 Maven + Java 21 构建项目
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .

# 复制 Spotless 所需的格式化配置
COPY config ./config

RUN mvn dependency:go-offline -B

COPY src ./src

RUN mvn clean package -DskipTests -B

# 第二阶段：运行 Spring Boot
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

ENV PORT=10000

EXPOSE 10000

ENTRYPOINT ["sh", "-c", "exec java -Xms64m -Xmx256m -Dserver.port=${PORT} -Dserver.address=0.0.0.0 -jar app.jar"]
