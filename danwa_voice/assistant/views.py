from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import ChatLog
from .services.llm import parse_intent
from .services.handlers import handle


@api_view(["POST"])
def chat(request):
    text = request.data.get("text", "").strip()
    if not text:
        return Response({"error": "text is required"}, status=400)

    session_id = request.data.get("session_id", "unknown")
    context = request.data.get("context") or {}

    intent_data = parse_intent(text, context)
    result = handle(intent_data, request.data.get("lat"), request.data.get("lng"), context)

    # Saving the log must never break the assistant
    try:
        ChatLog.objects.create(
            session_id=session_id,
            user_text=text,
            intent=intent_data.get("intent", ""),
            reply=result["reply"],
        )
    except Exception as e:
        print("ChatLog save failed:", e)

    return Response({"intent": intent_data.get("intent"), **result})