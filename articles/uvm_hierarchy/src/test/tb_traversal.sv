//
// Demystifying UVM: Иерархия
//
// Модуль для демонстрации обхода иерархии вложенности.
//

module tb_traversal;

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

        // Функция ~topdown()~ записывает полное иерархическое имя
        // каждого компонента в очередь перед обходом его потомков.

        begin

            string paths[$];
            topdown(c0, paths);

            //
            // Результатом вывода будет:
            //
            // | # Topdown:
            // | # c0
            // | # c0.c1
            // | # c0.c1.c2_1
            // | # c0.c1.c2_2
            // | # c0.c2
            //

            $display("Topdown:");
            foreach (paths[i]) begin
                $display("%s", paths[i]);
            end
        end

        // Функция ~bottomup()~ записывает полное иерархическое имя
        // компонента в очередь после обхода его потомков.

        begin

            string paths[$];
            bottomup(c0, paths);

            //
            // Результатом вывода будет:
            //
            // | # Bottomup:
            // | # c0.c1.c2_1
            // | # c0.c1.c2_2
            // | # c0.c1
            // | # c0.c2
            // | # c0
            //

            $display("Bottomup:");
            foreach (paths[i]) begin
                $display("%s", paths[i]);
            end

        end

        $finish();

    end

endmodule
