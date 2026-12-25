//
// Demystifying UVM: Иерархия
//
// Модуль для демонстрации ошибочного выбора родителя.
//

module tb_antipattern;

    // Импорт авторского пакета UVM.

    import sc_uvm_pkg::*;

    `include "uvm_object_defines.svh"

    class my_comp_0 extends uvm_component;

        `uvm_component_utils(my_comp_0)

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

    endclass

    class my_comp_1 extends uvm_component;

        `uvm_component_utils(my_comp_1)

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

    endclass

    // Допустим, мы хотим создать ~c0~ и ~c1~ на одном уровне
    // иерархии вложенности. Объявим оба указателя в топ-модуле, но
    // при создании ~c1~ передадим ~c0~ в качестве родителя.

    my_comp_0 c0;
    my_comp_1 c1;

    initial begin

        // Для ~c0~ передаём ~null~ вместо родителя, поэтому его
        // полное иерархическое имя совпадает с именем экземпляра.

        c0 = my_comp_0::type_id::create("c0", null);
        c1 = my_comp_1::type_id::create("c1", c0);

        //
        // Полное иерархическое имя ~c0.c1~ показывает, что ~c1~
        // является иерархическим потомком ~c0~, однако указатель
        // ~c1~ не является полем ~c0~.
        //
        // Результатом вывода будет:
        // | # c0.c1
        //

        $display("%s", c1.get_full_name()); // c0.c1

        $finish();

    end

endmodule
