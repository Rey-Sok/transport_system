import { NextRequest, NextResponse } from "next/server";

const UPSTREAM = (
  process.env.NEXT_PUBLIC_API_BASE_URL || "https://transport-api-rnn3.onrender.com/api/v1"
).replace(/\/+$/, "");

async function proxy(req: NextRequest, context: { params: Promise<{ path: string[] }> }) {
  const { path } = await context.params;
  const search = req.nextUrl.search || "";
  const targetUrl = `${UPSTREAM}/${path.join("/")}${search}`;

  const headers = new Headers();
  const auth = req.headers.get("authorization");
  if (auth) headers.set("authorization", auth);
  const contentType = req.headers.get("content-type");
  if (contentType) headers.set("content-type", contentType);
  headers.set("accept", "application/json");

  const hasBody = req.method !== "GET" && req.method !== "HEAD";
  const body = hasBody ? await req.text() : undefined;

  try {
    const upstreamRes = await fetch(targetUrl, {
      method: req.method,
      headers,
      body: body || undefined,
    });

    const text = await upstreamRes.text();
    return new NextResponse(text, {
      status: upstreamRes.status,
      headers: {
        "content-type": upstreamRes.headers.get("content-type") || "application/json",
      },
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : "Upstream API unreachable";
    return NextResponse.json({ success: false, message }, { status: 502 });
  }
}

export const GET = proxy;
export const POST = proxy;
export const PUT = proxy;
export const PATCH = proxy;
export const DELETE = proxy;
