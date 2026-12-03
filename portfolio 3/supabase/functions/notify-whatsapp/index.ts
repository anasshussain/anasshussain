// Sends you a WhatsApp message for every new booking.
// Called by a Supabase Database Webhook (INSERT on public.bookings).
// All secrets live in Supabase, never in the website.

const env = (key: string) => Deno.env.get(key) ?? "";

// WhatsApp template parameters may not contain new lines, tabs or long runs
// of spaces.
const clean = (value: unknown, max = 300) =>
  String(value ?? "").replace(/\s+/g, " ").trim().slice(0, max) || "-";

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("no", { status: 405 });

  const secret = env("WEBHOOK_SECRET");
  if (!secret || req.headers.get("x-webhook-secret") !== secret) {
    return new Response("unauthorized", { status: 401 });
  }

  const { record } = await req.json().catch(() => ({ record: null }));
  if (!record?.slot_start) return new Response("bad request", { status: 400 });

  const when = new Intl.DateTimeFormat("en-GB", {
    timeZone: "Asia/Karachi",
    dateStyle: "full",
    timeStyle: "short",
  }).format(new Date(record.slot_start));

  const values = [
    clean(record.name, 80),
    clean(record.email, 254),
    clean(when),
    clean(`${record.timeline} | ${record.budget} | ${record.idea}`, 500),
  ];

  const res = await fetch(
    `https://graph.facebook.com/${env("WHATSAPP_API_VERSION") || "v23.0"}/${
      env("WHATSAPP_PHONE_NUMBER_ID")
    }/messages`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${env("WHATSAPP_TOKEN")}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        messaging_product: "whatsapp",
        to: env("WHATSAPP_TO"),
        type: "template",
        template: {
          name: env("WHATSAPP_TEMPLATE") || "new_booking",
          language: { code: env("WHATSAPP_TEMPLATE_LANG") || "en" },
          components: [{
            type: "body",
            parameters: values.map((text) => ({ type: "text", text })),
          }],
        },
      }),
    },
  );

  if (!res.ok) console.error("WhatsApp error", res.status, await res.text());
  return new Response(res.ok ? "sent" : "failed", {
    status: res.ok ? 200 : 502,
  });
});
