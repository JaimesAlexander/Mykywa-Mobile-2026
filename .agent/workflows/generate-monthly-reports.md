---
description: Generates the monthly Spanish invoice (Factura) and roadmap update for BEZA.
---
# Monthly PM Reporting Workflow

This workflow automates the creation of the formal Spanish invoice and the project roadmap updates for the Mykywa Mobile project at the end of each billing cycle (the 18th of the month).

## Steps

1. **Information Gathering:**
   - Read the `.agent/task.md` or git commit history to identify all major features, UI refinements, and bug fixes completed within the last 30 days.
   - Determine the exact billing period dates (e.g., "18 de Marzo de 2026 - 18 de Abril de 2026").
   
2. **Invoice Generation (Factura de Servicios):**
   - Read the invoice template located at `docs/templates/factura_template.md`.
   - Translate the gathered accomplishments from Step 1 into formal, professional Colombian Spanish bullet points.
   - Replace the `{{FECHA_ACTUAL}}`, `{{NUMERO_FACTURA}}`, `{{FECHA_INICIO}}`, `{{FECHA_FIN}}`, and `{{HITO_O_LOGRO_X}}` placeholders with the correct data.
   - Verify that the total amount is exactly "$1,500,000 COP" and the Nequi/Bancolombia information is intact.
   - Save the completed document as `docs/YYYY-MM-DD_factura_servicios_beza.md` (using the current date).

3. **Roadmap Update:**
   - Read the current project roadmap (e.g., `docs/2026-03-11_project_roadmap_3_5_months_es.md`).
   - Move the completed milestones to a "Completado" section or check them off.
   - Add any new technical requirements or shifted priorities to the upcoming milestones based on the latest client feedback.
   - Save the updated roadmap as `docs/YYYY-MM-DD_project_roadmap_update_es.md`.

4. **Review:**
   - Notify the user with the `notify_user` tool, providing paths to the newly generated `factura` and `roadmap` for final review before sending.
