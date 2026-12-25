//
// Demystifying UVM: Иерархия
//
// Модуль для демонстрации создания вложенного компонента.
//

module tb_minimal;

    // Импорт авторского пакета UVM.

    import sc_uvm_pkg::*;

    // Подключение авторских макросов UVM.

    `include "uvm_object_defines.svh"

    // Класс дочернего компонента.

    class my_comp_1 extends uvm_component;

        `uvm_component_utils(my_comp_1)

        // Чтобы построить иерархию вложенности, конструктор каждого поль-
        // зовательского компонента должен передать ~name~ и ~parent~ в
        // конструктор базового класса вызовом ~super.new(name, parent)~.

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

    endclass

    // В методе ~build()~ родительский компонент создаёт ~c1~ и
    // передаёт ~this~ в ~type_id::create()~ в качестве указателя
    // на родителя.

    class my_comp_0 extends uvm_component;

        `uvm_component_utils(my_comp_0)

        my_comp_1 c1;

        // Чтобы построить иерархию вложенности, конструктор каждого поль-
        // зовательского компонента должен передать ~name~ и ~parent~ в
        // конструктор базового класса вызовом ~super.new(name, parent)~.

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // Передача ~this~ при создании потомка - основной приём
        // сборки иерархии вложенности.

        function void build();
            c1 = my_comp_1::type_id::create("c1", this);
        endfunction

    endclass

    my_comp_0 c0;

    initial begin

        // Для ~c0~ передаём ~null~ вместо родителя, поэтому его
        // полное иерархическое имя совпадает с именем экземпляра.

        c0 = my_comp_0::type_id::create("c0", null);

        // В методе ~build()~ родительский компонент создаёт ~c1~ и
        // передаёт ~this~ в ~type_id::create()~ в качестве указателя на
        // родителя.

        c0.build();

        $finish();

    end

endmodule
