import type { Metadata } from "next";
import "./style.css";
export const metadata: Metadata = { title: "ZenXCloud MC — Control Panel", description: "Power Beyond Hosting" };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}