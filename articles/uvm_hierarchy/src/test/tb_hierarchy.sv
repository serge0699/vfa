//
// Demystifying UVM: Иерархия
//
// Модуль для демонстрации построения иерархии вложенности.
//

module tb_hierarchy;

    // Импорт авторского пакета UVM.

    import sc_uvm_pkg::*;

    // Импорт тестового пакета.
    // См. файл test_pkg.sv.

    import test_pkg::*;

    initial begin

        my_comp_0 c0;

        c0 = my_comp_0::type_id::create("c0", null);

        // Класс ~my_comp_0~ создаёт компоненты ~c1~ и ~c2~, затем
        // вызывает ~c1.build()~, чтобы собрать иерархию вложенности
        // компонента ~c1~.

        c0.build();

        //
        // Полные иерархические имена отражают положение экземпляров
        // в дереве иерархии вложенности.
        //
        // Результатом вывода будет:
        //
        // | # c0
        // | # c0.c1
        // | # c0.c1.c2_1
        // | # c0.c1.c2_2
        // | # c0.c2
        //

        $display("%s", c0        .get_full_name());
        $display("%s", c0.c1     .get_full_name());
        $display("%s", c0.c1.c2_1.get_full_name());
        $display("%s", c0.c1.c2_2.get_full_name());
        $display("%s", c0.c2     .get_full_name());

        $finish();

    end

endmodule
