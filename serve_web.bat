@echo off
echo Serving Mykywa Mobile Web Build (HTML Renderer)...
echo Open http://localhost:8080 in your browser.
call flutter pub global activate dhttpd
call flutter pub global run dhttpd --path build\web
