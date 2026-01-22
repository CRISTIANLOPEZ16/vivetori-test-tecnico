# 📌 Requisitos del README

El repositorio incluye obligatoriamente la siguiente información:

---

## 1. 🌐 URL del Dashboard activo

El dashboard fue desarrollado utilizando **Vite + React**.  
Durante su implementación se realizaron algunos **supuestos funcionales**, ya que en un sistema de tickets real normalmente se manejan múltiples criterios (prioridad, usuario, estado, SLA, etc.). Para este ejercicio se **minimizó el alcance** con el objetivo de mantener el foco en la clasificación automática de tickets.

Se implementó:
- Un **login básico** mediante **Supabase Authentication**.
- **Conexión en tiempo real** para la visualización de tickets.
- Un flujo simple de creación y análisis de tickets.

🔗 **Dashboard activo:**  
👉 https://vivetori-front.vercel.app/

---

## 2. 🐍 URL de la API de Python activa

La API backend fue desarrollada en **Python** y expone un endpoint principal para la **clasificación de tickets**.  
Dentro del dashboard se implementaron **mecanismos de fallback** para garantizar continuidad del servicio ante posibles fallos del modelo principal.

### Estrategia de modelos

1. **Modelo principal**  
   - `openai/gpt-4o-mini`  
   - Seleccionado por su **balance entre costo y performance**.

2. **Primer fallback**  
   - `cardiffnlp/twitter-xlm-roberta-base-sentiment` (Hugging Face)  
   - Utilizado exclusivamente para análisis de sentimiento.

3. **Segundo fallback**  
   - Clasificación directa basada en **reglas y keywords**, sin uso de modelos de ML/LLM.

🔗 **Endpoints activos:**
- Health check:  
  👉 https://vivetori-back.vercel.app/health
- Procesamiento de tickets:  
  👉 https://vivetori-back.vercel.app/process-ticket

### Ejemplo de prueba con `curl`

```bash
curl --location 'https://vivetori-back.vercel.app/process-ticket' \
--header 'Content-Type: application/json' \
--data '{
  "ticket_id": "cfadfb6d-6f5d-4266-ab31-45541bf44cb6",
  "description": "La aplicación funciona, no es fantástica ni mala, trabajo aceptable"
}'
```

### 3. Estrategia usada para propmpt engineering
Usé prompt engineering orientado a salida estructurada: system prompt con reglas/enum cerrados para category y sentiment, más {format_instructions} del PydanticOutputParser para obligar JSON tipado (TicketAnalysis) con temperature=0. Si el LLM falla o no parsea, activo fallbacks: HF para sentimiento + reglas por keywords para categoría, y como último recurso sentimiento neutral.