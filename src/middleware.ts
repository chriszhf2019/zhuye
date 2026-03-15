import { clerkMiddleware, createRouteMatcher } from "@clerk/nextjs/server";
import { NextResponse } from "next/server";

const isProtectedRoute = createRouteMatcher([
  '/admin/:path*',
  '/api/admin/:path*',
]);

const isPublicRoute = createRouteMatcher([
  '/login(.*)',
  '/sign-up(.*)',
]);

export default clerkMiddleware((auth, request) => {
  if (isProtectedRoute(request)) {
    auth.protect();
  }

  if (isPublicRoute(request)) {
    return NextResponse.next();
  }
});

export const config = {
  matcher: [
    '/((?!.*\\..*|_next).*)',
    '/(api|trpc)(.*)',
  ],
};
