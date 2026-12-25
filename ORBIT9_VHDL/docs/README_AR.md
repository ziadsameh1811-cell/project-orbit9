# ORBIT 9: The Lost Galaxy (نسخة VHDL)

> مهم: الكود اتحوّل لـVHDL، لكن **ماتعملش له Compile ولا Simulation** في البيئة اللي اتحوّل فيها (مفيش Simulator). التفاصيل الكاملة في `README.md` (بالإنجليزي).

## تنظيم الملفات
- `pkg/orbit9_pkg.vhd` الـPackage (الأنواع، الأكواد، الدوال المساعدة، الـComponents)
- `src/` الـHardware (يتضاف كـ Design source). الـTop هو `orbit9_top.vhd`
- `sim/tb_orbit9.vhd` الـTestbench (للـSimulation فقط)، و`sim/expected_trace.txt` الناتج المتوقع
- `gui/orbit9_gui.html` واجهة العرض

## وظيفة الـEntities
| الملف | الوظيفة |
|---|---|
| pc | عنوان التعليمة الحالية |
| instruction_memory | برنامج المهمة |
| control_unit | يطلع إشارات التحكم من الـopcode |
| register_file | 32 Register |
| sign_extend | توسيع 16 لـ32 bit |
| alu_control | يحدد عملية الـALU |
| alu | add, sub, and, or, slt |
| data_memory | المدخلات والمخرجات |
| adder / mux2 | الجمع والاختيار |
| orbit9_core | يربط كل ما سبق (نفس توصيلات orbit9_top الأصلي) |
| orbit9_top | الـTop بنفس الـ6 ports الأصلية، يحتوي orbit9_core |

## التشغيل على ISE 14.7
1. File ثم New Project، الاسم `orbit9`، والـTop-level type: HDL.
2. Family: Spartan6، Device: XC6SLX9، Package: TQG144، Speed: -3، Simulator: ISim، Language: **VHDL**.
3. Project ثم Add Source: `pkg/orbit9_pkg.vhd` وكل ملفات `src`.
4. Add Source: `tb_orbit9.vhd` واختاري Association = Simulation.
5. فوق اختاري View: Simulation، وحددي `tb_orbit9`.
6. تحت ISim Simulator: Behavioral Check Syntax، وبعدين Simulate Behavioral Model.
7. في Console بتاع ISim اكتبي `restart` ثم `run all`. الـSimulation بيقف لوحده في الآخر.
8. المفروض تظهر `ALL TESTS PASSED`.
9. ملف `orbit9_trace.txt` هيتكتب في فولدر المشروع؛ قارنيه بـ`sim/expected_trace.txt`.

للـSynthesis (اختياري): View: Implementation، حددي `orbit9_top` ثم Synthesize. مفيش ملف UCF للبوردة.

## تشغيل الواجهة
افتحي `orbit9_gui.html` في أي متصفح، وحمّلي `orbit9_trace.txt`، ثم تشغيل.

## Test Cases
نفس الـ3 اختبارات الأصلية (عدد التعليمات: 72 و56 و41 شامل j الأخيرة) — الجدول في `README.md`.
