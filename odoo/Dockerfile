# ============================================================
# 🐳 Odoo Dockerfile
# Base: Official Odoo 17 image
# ============================================================

FROM odoo:17.0

# Metadata
LABEL maintainer="Fernando Carvalho Valentim"
LABEL description="Odoo 17 - Customized for production"
LABEL version="1.0.0"

# Switch to root for system packages
USER root

# Install extra system dependencies (if needed for custom modules)
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl \
        gettext \
    && rm -rf /var/lib/apt/lists/*

# Copy custom addons
COPY addons/ /mnt/extra-addons/

# Copy Odoo configuration
COPY config/odoo.conf /etc/odoo/odoo.conf

# Ensure correct permissions
RUN chown -R odoo:odoo /mnt/extra-addons /etc/odoo/odoo.conf \
    && chmod 640 /etc/odoo/odoo.conf

# Create log directory with proper permissions
RUN mkdir -p /var/log/odoo \
    && chown -R odoo:odoo /var/log/odoo

# Switch back to odoo user (security best practice)
USER odoo

# Expose Odoo port
EXPOSE 8069 8071 8072

# Healthcheck
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
    CMD curl -fs http://localhost:8069/web/health || exit 1

# Start Odoo
CMD ["odoo", "--config=/etc/odoo/odoo.conf"]
