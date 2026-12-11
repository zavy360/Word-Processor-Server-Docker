FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS base
WORKDIR /app
EXPOSE 80
ENV SYNCFUSION_LICENSE_KEY=""
ENV SPELLCHECK_DICTIONARY_PATH=""
ENV SPELLCHECK_JSON_FILENAME=""
# Two dictionaries are registered in Data/spellcheck.json (en-AU and en-US), so keep
# both cached rather than letting the default of 1 evict one on every language switch.
ENV SPELLCHECK_CACHE_COUNT="2"
RUN echo "deb http://deb.debian.org/debian bullseye main contrib" > /etc/apt/sources.list \
    && apt-get update \
    && apt-get install -y libfontconfig ttf-mscorefonts-installer fonts-noto-cjk
FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build

WORKDIR /source
COPY ["src/ej2-documenteditor-server/ej2-documenteditor-server.csproj", "./ej2-documenteditor-server/ej2-documenteditor-server.csproj"]
COPY ["src/ej2-documenteditor-server/NuGet.Config", "./ej2-documenteditor-server/"]
RUN dotnet tool install --global dotnet-outdated-tool --version 4.6.0
ENV PATH="$PATH:/root/.dotnet/tools"
RUN dotnet outdated --upgrade --no-restore "./ej2-documenteditor-server/ej2-documenteditor-server.csproj"
RUN dotnet restore "./ej2-documenteditor-server/ej2-documenteditor-server.csproj"
COPY . .
WORKDIR "/source/src"
RUN dotnet build -c Release -o /app

FROM build AS publish
RUN dotnet publish -c Release -o /app

FROM base AS final
WORKDIR /app
COPY --from=publish /app .
ENTRYPOINT ["dotnet", "ej2-documenteditor-server.dll"]