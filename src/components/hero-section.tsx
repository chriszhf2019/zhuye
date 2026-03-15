"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";

export function HeroSection() {
  return (
    <section
      aria-labelledby="hero-title"
      className={cn(
        "relative py-16 sm:py-20 lg:py-24",
        "overflow-hidden"
      )}
    >
      <div className="absolute inset-0">
        <div className="absolute inset-0 bg-gradient-to-br from-primary/3 via-transparent to-secondary/3" />
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(59,130,246,0.06),transparent_70%)]" />
      </div>

      <div className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
        <motion.div
          initial={{ opacity: 0, y: 16 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6 }}
        >
          <h1
            id="hero-title"
            className={cn(
              "text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-bold",
              "tracking-tight mb-4",
              "bg-gradient-to-r from-foreground via-foreground/90 to-foreground/70",
              "bg-clip-text text-transparent"
            )}
          >
            VeloLabs.top
          </h1>
        </motion.div>

        <motion.p
          initial={{ opacity: 0, y: 16 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.1 }}
          className={cn(
            "text-base sm:text-lg md:text-xl",
            "text-muted-foreground mb-6 max-w-2xl mx-auto"
          )}
        >
          在实验中进化，在反馈中成长
        </motion.p>

        <motion.p
          initial={{ opacity: 0, y: 16 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.15 }}
          className={cn(
            "text-sm text-muted-foreground/70",
            "max-w-xl mx-auto"
          )}
        >
          每一个点击，都是对创新的燃料
        </motion.p>
      </div>
    </section>
  );
}
