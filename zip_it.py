import zipfile
import os

with zipfile.ZipFile('kheduthisab_ALL_IN_ONE_UPDATE.zip', 'w', zipfile.ZIP_DEFLATED) as f:
    # Add flutter web build
    for root, dirs, files in os.walk('build/web'):
        for file in files:
            file_path = os.path.join(root, file)
            arcname = os.path.relpath(file_path, 'build/web').replace('\\', '/')
            f.write(file_path, arcname)
            
    # Add PHP API files
    f.write('hosting/api.php', 'api.php')
    f.write('hosting/config.php', 'config.php')
    f.write('hosting/mailer.php', 'mailer.php')
    
    # Add templates
    if os.path.exists('hosting/templates'):
        for root, dirs, files in os.walk('hosting/templates'):
            for file in files:
                file_path = os.path.join(root, file)
                arcname = 'templates/' + file
                f.write(file_path, arcname)
