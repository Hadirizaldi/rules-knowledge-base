# Error Handling

- Don't swallow exceptions silently. If you catch, either log, return meaningful message, or rethrow.
- Only try-catch at boundaries (controller, external API calls). Let internal errors bubble up naturally.
- Validate inputs at the entry point, not deep inside business logic.
