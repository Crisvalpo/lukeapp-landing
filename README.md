# LukeLanding

Portada pública de LukeAPP en [www.lukeapp.cl](https://www.lukeapp.cl/). El dominio [lukeapp.cl](https://lukeapp.cl/) redirige a esa dirección.

- Código fuente en [Crisvalpo/lukeapp-landing](https://github.com/Crisvalpo/lukeapp-landing), rama `master`.
- Sitio estático sin paso de compilación. El banner de Navidad usa `navidad-banner.webp`.
- Producción en Oracle (`oracle-ssh`). El proceso PM2 `lukeapp-landing` sirve `~/lukeapp-landing` por el puerto 3050. Cloudflare publica el sitio mediante `oracle-vm-tunnel`.

## Publicar desde PowerShell

```powershell
ssh oracle-ssh "mkdir -p ~/lukeapp-landing-tmp"
scp index.html navidad-banner.webp deploy-landing.sh oracle-ssh:lukeapp-landing-tmp/
ssh oracle-ssh "bash ~/lukeapp-landing-tmp/deploy-landing.sh"
```

El script compara el archivo en disco con el que sirve el puerto 3050 antes de reemplazarlo. Guarda una copia del HTML anterior y comprueba que el nuevo HTML y la imagen respondan en el origen. Después revisa la versión pública.
