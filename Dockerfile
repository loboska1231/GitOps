# збирання проєкту
FROM maven:3.9.15-eclipse-temurin-21 AS builder
WORKDIR /app

# копіюємо спочатку pom.xml
COPY pom.xml .
# Завантажуємо залежності в офлайн-режим.
RUN mvn dependency:go-offline -B
# Копіюємо вихідний код і збираємо проєкт
COPY src ./src
RUN mvn clean package -DskipTests

# Виконання (Runtime stage)
# Використовуємо мінімалістичний JRE (на базі Alpine Linux), а не JDK.
# Нам більше не потрібен Maven чи компілятор, лише середовище для виконання.
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
# БЕЗПЕКА: Створюємо непривілейованого користувача та групу.
# У Kubernetes (і GitOps зокрема) дуже поганою практикою є запуск контейнерів від root.
RUN addgroup -S springgroup && adduser -S springuser -G springgroup
USER springuser:springgroup

# Копіюємо готовий .jar файл з Етапу 1 (builder)
# Зверніть увагу: ми копіюємо лише ОДИН файл, залишаючи весь сміттєвий кеш Maven позаду.
COPY --from=builder /app/target/*.jar app.jar
# Вказуємо, який порт слухає наш застосунок (документаційний характер)
EXPOSE 8080
# Точка входу — команда запуску Spring Boot застосунку
ENTRYPOINT ["java", "-jar", "app.jar"]

