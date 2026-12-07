/**
 * Join class names, ignoring falsy values.
 * Usage: cn("px-2", isActive && "bg-blue-600")
 */
export function cn(...classes: Array<string | false | null | undefined>): string {
  return classes.filter(Boolean).join(" ");
}
