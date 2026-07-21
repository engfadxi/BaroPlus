import os
import django
from django.db import models

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.apps import apps

apps_to_process = ['academics', 'accounts', 'community', 'exams', 'notifications', 'ranking', 'scholarships', 'universities']

for app_name in apps_to_process:
    try:
        app_config = apps.get_app_config(app_name)
    except LookupError:
        continue
    
    admin_file_path = os.path.join(app_config.path, 'admin.py')
    
    if os.path.exists(admin_file_path):
        with open(admin_file_path, 'r', encoding='utf-8') as f:
            admin_content = f.read()
    else:
        admin_content = "from django.contrib import admin\nfrom .models import *\n\n"
        
    models_to_add = []
    
    for model in app_config.get_models():
        model_name = model.__name__
        if f"@admin.register({model_name})" in admin_content or f"admin.site.register({model_name}" in admin_content or f"class {model_name}Admin" in admin_content:
            continue
            
        # Determine fields
        all_fields = model._meta.get_fields()
        
        list_display = []
        search_fields = []
        list_filter = []
        
        for field in all_fields:
            if isinstance(field, (models.CharField, models.EmailField, models.TextField, models.SlugField)):
                if not isinstance(field, models.TextField):
                    search_fields.append(field.name)
                list_display.append(field.name)
            elif isinstance(field, (models.BooleanField, models.DateTimeField, models.DateField, models.ForeignKey)):
                list_filter.append(field.name)
                if isinstance(field, (models.BooleanField, models.DateTimeField, models.DateField)):
                    list_display.append(field.name)
            elif isinstance(field, (models.IntegerField, models.DecimalField, models.FloatField, models.AutoField, models.BigAutoField)):
                list_display.append(field.name)
                
        # Keep list_display reasonable
        list_display = [f for f in list_display if not f.endswith('_ptr') and not f.endswith('_set')]
        search_fields = [f for f in search_fields if not f.endswith('_ptr') and not f.endswith('_set')]
        list_filter = [f for f in list_filter if not f.endswith('_ptr') and not f.endswith('_set') and not field.many_to_many]
        
        if 'id' in list_display:
            list_display.remove('id')
            list_display.insert(0, 'id')
            
        list_display = list_display[:6]
        search_fields = search_fields[:4]
        list_filter = list_filter[:4]
        
        ordering = ['-id']
        if 'created_at' in [f.name for f in all_fields]:
            ordering = ['-created_at']
            
        code = f"@admin.register({model_name})\n"
        code += f"class {model_name}Admin(admin.ModelAdmin):\n"
        if list_display:
            code += f"    list_display = {repr(tuple(list_display) if len(list_display) > 1 else '(' + repr(list_display[0]) + ',)')}\n"
        if search_fields:
            code += f"    search_fields = {repr(tuple(search_fields) if len(search_fields) > 1 else '(' + repr(search_fields[0]) + ',)')}\n"
        if list_filter:
            code += f"    list_filter = {repr(tuple(list_filter) if len(list_filter) > 1 else '(' + repr(list_filter[0]) + ',)')}\n"
        if ordering:
            code += f"    ordering = {repr(tuple(ordering) if len(ordering) > 1 else '(' + repr(ordering[0]) + ',)')}\n"
        code += "\n\n"
        
        models_to_add.append(code)
        
    if models_to_add:
        if "from .models import" not in admin_content and "from .models import *" not in admin_content:
            if "from django.contrib import admin" not in admin_content:
                admin_content = "from django.contrib import admin\n" + admin_content
            import_statement = "from .models import *\n\n"
            # insert after django imports
            lines = admin_content.split('\n')
            for i, line in enumerate(lines):
                if not line.startswith('import ') and not line.startswith('from '):
                    lines.insert(i, import_statement)
                    break
            admin_content = '\n'.join(lines)
            
        with open(admin_file_path, 'a', encoding='utf-8') as f:
            if not admin_content.endswith('\n\n'):
                f.write('\n\n')
            if 'from .models import' not in admin_content and 'from . import models' not in admin_content:
                f.write('from .models import *\n\n')
            f.write("".join(models_to_add))
        print(f"Updated {app_name}/admin.py with {len(models_to_add)} new models.")
