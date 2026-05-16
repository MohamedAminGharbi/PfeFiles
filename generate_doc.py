# -*- coding: utf-8 -*-
import os
from docx import Document
from docx.shared import Pt, RGBColor
from docx.enum.text import WD_PARAGRAPH_ALIGNMENT

def main():
    doc = Document()
    
    # Title
    title = doc.add_heading('Documentation du Code Source - ISET SISI', 0)
    title.alignment = WD_PARAGRAPH_ALIGNMENT.CENTER
    
    doc.add_paragraph('Ce document contient le code source commente en francais pour les fichiers .js, .json, .sql, .html et .css du projet. Les commentaires sont affiches en vert.')
    
    # Extensions to include
    extensions = ('.js', '.json', '.sql', '.html', '.css')
    
    # Directories to scan
    search_dirs = [
        os.path.join(os.getcwd(), 'backend'),
        os.path.join(os.getcwd(), 'assets', 'translations')
    ]
    
    # Exclude directories
    exclude_dirs = ['node_modules', '.git', 'uploads']
    
    for search_dir in search_dirs:
        for root, dirs, files in os.walk(search_dir):
            dirs[:] = [d for d in dirs if d not in exclude_dirs]
            
            for file in files:
                if file.endswith(extensions):
                    filepath = os.path.join(root, file)
                    rel_path = os.path.relpath(filepath, os.getcwd())
                    
                    try:
                        with open(filepath, 'r', encoding='utf-8') as f:
                            content = f.read()
                        
                        heading = doc.add_heading(rel_path, level=1)
                        
                        p = doc.add_paragraph()
                        
                        lines = content.split('\n')
                        in_block_comment = False
                        block_end = ''
                        
                        for i, line in enumerate(lines):
                            end_char = '\n' if i < len(lines) - 1 else ''
                            
                            if file.endswith('.json'):
                                run = p.add_run(line + end_char)
                                run.font.name = 'Consolas'
                                run.font.size = Pt(9)
                                continue
                            
                            if in_block_comment:
                                run = p.add_run(line + end_char)
                                run.font.name = 'Consolas'
                                run.font.size = Pt(9)
                                run.font.color.rgb = RGBColor(0, 150, 0)
                                if block_end in line:
                                    in_block_comment = False
                                continue
                                
                            if '/*' in line:
                                idx = line.find('/*')
                                run1 = p.add_run(line[:idx])
                                run1.font.name = 'Consolas'
                                run1.font.size = Pt(9)
                                
                                run2 = p.add_run(line[idx:] + end_char)
                                run2.font.name = 'Consolas'
                                run2.font.size = Pt(9)
                                run2.font.color.rgb = RGBColor(0, 150, 0)
                                if '*/' not in line[idx:]:
                                    in_block_comment = True
                                    block_end = '*/'
                                continue
                                
                            if '<!--' in line:
                                idx = line.find('<!--')
                                run1 = p.add_run(line[:idx])
                                run1.font.name = 'Consolas'
                                run1.font.size = Pt(9)
                                
                                run2 = p.add_run(line[idx:] + end_char)
                                run2.font.name = 'Consolas'
                                run2.font.size = Pt(9)
                                run2.font.color.rgb = RGBColor(0, 150, 0)
                                if '-->' not in line[idx:]:
                                    in_block_comment = True
                                    block_end = '-->'
                                continue

                            # Single line comments
                            idx_js = -1
                            temp_idx = line.find('//')
                            while temp_idx != -1:
                                if temp_idx == 0 or line[temp_idx-1] != ':':
                                    idx_js = temp_idx
                                    break
                                temp_idx = line.find('//', temp_idx + 2)
                                
                            idx_sql = line.find('-- ')
                            
                            idx = -1
                            if idx_js != -1 and idx_sql != -1:
                                idx = min(idx_js, idx_sql)
                            else:
                                idx = max(idx_js, idx_sql)
                                
                            if idx != -1:
                                run1 = p.add_run(line[:idx])
                                run1.font.name = 'Consolas'
                                run1.font.size = Pt(9)
                                
                                run2 = p.add_run(line[idx:] + end_char)
                                run2.font.name = 'Consolas'
                                run2.font.size = Pt(9)
                                run2.font.color.rgb = RGBColor(0, 150, 0)
                            else:
                                run = p.add_run(line + end_char)
                                run.font.name = 'Consolas'
                                run.font.size = Pt(9)
                        
                    except Exception as e:
                        print(f"Erreur lors de la lecture de {rel_path}: {e}")

    desktop = os.path.join(os.path.expanduser('~'), 'Desktop')
    output_path = os.path.join(desktop, 'Code_Source_Commente_Vert.docx')
    doc.save(output_path)
    print(f"Document genere avec succes : {output_path}")

if __name__ == '__main__':
    main()
