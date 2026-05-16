@echo off
echo ========================================================
echo Demarrage du Tunnel Securise avec Ngrok
echo ========================================================
echo.
echo Ce script va exposer votre serveur Node (port 3000) a internet.
echo.
echo IMPORTANT: Assurez-vous d'avoir ajoute votre Authtoken Ngrok
echo via la commande: npx ngrok config add-authtoken VOTRE_TOKEN
echo.
echo Une URL s'affichera ci-dessous. Copiez-la et mettez-la dans
echo votre fichier api_service.dart (baseUrl).
echo.
npx ngrok http 3000
pause
