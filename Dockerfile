# ===============================
# Base image for runtime
# ===============================
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 5000

# ===============================
# Build stage
# ===============================
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# انسخ ملف المشروع فقط أولًا (لتقليل الوقت عند rebuild)
COPY ReportsAPI.csproj ./

# استرجاع الحزم
RUN dotnet restore ReportsAPI.csproj

# انسخ باقي ملفات المشروع
COPY . ./

# Build و Publish مع إعدادات Production
RUN dotnet publish ReportsAPI.csproj -c Release -o /app/publish \
    /p:EnvironmentName=Production \
    /p:DebugType=None \
    /p:DebugSymbols=false

# ===============================
# Final stage (runtime)
# ===============================
FROM base AS final
WORKDIR /app

# انسخ ملفات النشر من مرحلة البناء
COPY --from=build /app/publish .

# إعداد المتغيرات للـ ASP.NET Core
ENV DOTNET_RUNNING_IN_CONTAINER=true
ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false
ENV ASPNETCORE_URLS=http://+:5000
ENV ASPNETCORE_ENVIRONMENT=Production

# أمر التشغيل
ENTRYPOINT ["dotnet", "ReportsAPI.dll"]
