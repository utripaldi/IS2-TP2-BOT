# FluFlix Bot — Asistente Conversacional de Telegram

Bot conversacional de Telegram desarrollado en **Ruby 3.3.6** que funciona como interfaz en lenguaje natural del sistema **Paraná**, conectándose con **[IS2-TP2-API](https://github.com/utripaldi/IS2-TP2-API)** y utilizando **Google Gemini** para comprensión del lenguaje (NLU) y traducción de sinopsis.

## Contexto y equipo

Trabajo Práctico 2 (proyecto integrador final) de la asignatura **TA049 - Ingeniería de Software II** (Cátedra Nicolás Páez, Facultad de Ingeniería de la Universidad de Buenos Aires - FIUBA, 2° cuatrimestre 2026).  
Implementado con arquitectura **Ports & Adapters (Hexagonal)**, **TDD** con RSpec + WebMock/VCR, RuboCop (0 ofensas), trazabilidad mediante *correlation ID* (`cid`) y despliegue en contenedores/Kubernetes.

**Autores (Grupo Paraná):**
- **Ulises Valentín Tripaldi** — [@utripaldi](https://github.com/utripaldi)
- **Maycol Mei Li**
- **Ana Irina Elizondo**

---

## Cómo funciona

En lugar de exigir comandos estrictos, el usuario conversa en **lenguaje natural** (por ejemplo: *"Me quiero registrar como Juan con mail juan@test.com"*, *"Recomendame algo para ver"*, *"Agregá Inception a mi lista"* o *"Mostrame mis likes"*):

1. **Comprensión de lenguaje natural (`AdaptadorGemini`):**
   - Clasifica la intención (`saludo`, `registrarse`, `dar_nombre`, `dar_email`, `pedir_sugerencias`, `pedir_novedades`, `agregar_a_lista`, `ver_lista`, `eliminar_de_lista`, `consultar_likes`, `ayuda`) y extrae entidades (`nombre`, `email`, `titulo`).
   - Gestiona diálogo multi-turno (*slot filling*) mediante `Sesion` cuando faltan datos para completar el registro.
   - Traduce al español las sinopsis cinematográficas externas provistas por OMDb.
2. **Orquestación de dominio (`AsistenteConversacion` / `DespachadorIntenciones`):**
   - Ejecuta los casos de uso (`RegistrarUsuario`, `Sugeridor`, `Novedades`, `AdministrarMiLista`, `ConsultaLikes`, `Calificador`) desacoplados a través de puertos (`PuertoIA`, `PuertoAPI`).
3. **Comunicación con la API (`AdaptadorApi`):**
   - Invoca los endpoints de `parana-api` autenticándose con `X-Api-Key` (`BOT_API_KEY`) y propagando el header `cid`.
4. **Calificaciones interactivas (`Routes`):**
   - Responde a *callback queries* (`calificar:<codigo>:<puntaje>`) generados por los botones inline que la API envía cuando el usuario registra una visualización.
   - Comandos directos soportados: `/start` y `/version`.

### Estructura del proyecto

- `app.rb` y `app/bot_client.rb`: punto de entrada, polling de Telegram, logger y generación de `cid`.
- `app/routes.rb`: manejo de comandos, callbacks inline y flujo conversacional.
- `app/dominio/`: entidades y casos de uso puros.
- `app/puertos/`: contratos `PuertoAPI` y `PuertoIA`.
- `app/adaptadores/`: `AdaptadorApi`, `AdaptadorGemini` y adaptadores mock para testing.
- `app/presentadores/`: formateo de mensajes para Telegram (`Presentador*`).
- `spec/`: pruebas unitarias y de integración (`bot_client_spec.rb`) con WebMock.

---

## Cómo configurarlo y usarlo

### 1. Requisitos previos
- Tener levantada una instancia de **[IS2-TP2-API](https://github.com/utripaldi/IS2-TP2-API)**.
- Crear un bot en Telegram con [@BotFather](https://t.me/BotFather) (`/newbot`) para obtener el `TELEGRAM_TOKEN`.
- Contar con una API key de Google Gemini (`GEMINI_API_KEY`).

### 2. Variables de entorno
Copiar `.env.example` a `.env` y completar:
```dotenv
LOG_LEVEL=debug
LOG_URL=
TELEGRAM_TOKEN=<TU_TELEGRAM_TOKEN>
TELEGRAM_USERNAME=<TU_TELEGRAM_USERNAME>
API_URL=http://localhost:3000
BOT_API_KEY=<CLAVE_ESTATICA_DEL_BOT>
GEMINI_API_KEY=<TU_GEMINI_API_KEY>
GEMINI_URL_BASE=https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent
```

### 3. Tests y ejecución local
```bash
bundle install
APP_MODE=test bundle exec rake   # Ejecuta RSpec (con WebMock) y RuboCop
./start_app.sh                   # Inicia el bot (bundle exec ruby app.rb)
```

### 4. Con Docker Compose (desarrollo)
```bash
./start_dev_containers.sh
# Dentro del contenedor:
bundle install
APP_MODE=test bundle exec rake
```
