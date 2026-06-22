import pdfplumber
import os

pdf_name = "book.pdf" 
MAX_CHARS_PER_FILE = 400000 

if os.path.exists(pdf_name):
    print("✓ বড় পিডিএফ ফাইলটি পাওয়া গেছে। টেক্সট এক্সট্র্যাক্ট করা শুরু হচ্ছে (কিছুটা সময় লাগতে পারে)...")
    try:
        full_text = ""
        with pdfplumber.open(pdf_name) as pdf:
            total_pages = len(pdf.pages)
            print(f"মোট পেজ সংখ্যা: {total_pages}")
            
            for i, page in enumerate(pdf.pages):
                extracted = page.extract_text()
                if extracted:
                    full_text += extracted + "\n"
                
                if (i + 1) % 50 == 0 or (i + 1) == total_pages:
                    print(f"প্রглеждаন: {i + 1}/{total_pages} পেজ প্রসেসড...")

        file_count = 1
        current_chunk = ""
        
        for line in full_text.split('\n'):
            if len(current_chunk) + len(line) < MAX_CHARS_PER_FILE:
                current_chunk += line + "\n"
            else:
                out_name = f"extracted_text_part_{file_count}.txt"
                with open(out_name, "w", encoding="utf-8") as f:
                    f.write(current_chunk)
                print(f"💾 তৈরি হয়েছে: {out_name}")
                
                file_count += 1
                current_chunk = line + "\n"
        
        if current_chunk.strip():
            out_name = f"extracted_text_part_{file_count}.txt"
            with open(out_name, "w", encoding="utf-8") as f:
                f.write(current_chunk)
            print(f"💾 তৈরি হয়েছে: {out_name}")

        print(f"\n�� সম্পূর্ণ প্রসেস শেষ! মোট {file_count}টি টেক্সট ফাইল তৈরি হয়েছে।")

    except Exception as e:
        print(f"❌ কোনো একটি সমস্যা হয়েছে: {e}")
else:
    print(f"❌ এরর: '{pdf_name}' ফাইলটি 'porikkhok' ফোল্ডারের ভেতর খুঁজে পাওয়া যায়নি!")
