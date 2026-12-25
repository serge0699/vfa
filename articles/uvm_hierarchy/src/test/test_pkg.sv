//
// Demystifying UVM: Иерархия
//
// Тестовый пакет для демонстрации построения
// и обхода иерархии вложенности.
//

package test_pkg;

    // Импорт авторского пакета UVM.

    import sc_uvm_pkg::*;

    // Подключение авторских макросов UVM.

    `include "uvm_object_defines.svh"

    // У ~my_comp_2~ нет иерархических потомков.

    class my_comp_2 extends uvm_component;

        `uvm_component_utils(my_comp_2)


        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

    endclass

    // Класс ~my_comp_1~ создаёт два экземпляра ~my_comp_2~.

    class my_comp_1 extends uvm_component;

        `uvm_component_utils(my_comp_1)

        my_comp_2 c2_1;
        my_comp_2 c2_2;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // В ~create()~ передаём имя и ~this~ в качестве
        // указателя на родителя.

        virtual function void build();
            c2_1 = my_comp_2::type_id::create("c2_1", this);
            c2_2 = my_comp_2::type_id::create("c2_2", this);
        endfunction

    endclass

    // Класс ~my_comp_0~ создаёт компоненты ~c1~ и ~c2~, затем
    // вызывает ~c1.build()~, чтобы собрать иерархию вложенности
    // компонента ~c1~.

    class my_comp_0 extends uvm_component;

        `uvm_component_utils(my_comp_0)

        // В экземпляре ~c0~ разместим компоненты ~c1~ и ~c2~.

        my_comp_1 c1;
        my_comp_2 c2;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // В ~create()~ передаём имя и ~this~ в качестве
        // указателя на родителя.

        virtual function void build();

            c1 = my_comp_1::type_id::create("c1", this);
            c2 = my_comp_2::type_id::create("c2", this);

            // Вызываем ~c1.build()~, чтобы собрать иерархию
            // вложенности компонента ~c1~.

            c1.build();
    
        endfunction

    endclass

    // Рекурсивный обход иерархии сверху вниз.

    function automatic void topdown(uvm_component comp, ref string paths[$]);

        uvm_component children[$];

        // Записываем полное иерархическое имя каждого компонента
        // в очередь перед обходом его потомков.

        paths.push_back(comp.get_full_name());

        // Метод ~get_children()~ дополняет переданную очередь
        // потомками компонента, для которого был вызван.

        comp.get_children(children);

        // Чтобы обойти дерево иерархии вложенности в глубину,
        // рекурсивно вызовем функцию обхода для каждого
        // полученного потомка.

        foreach (children[i])
            topdown(children[i], paths);

    endfunction

    // Рекурсивный обход иерархии снизу вверх.

    function automatic void bottomup(uvm_component comp, ref string paths[$]);

        uvm_component children[$];

        // Метод ~get_children()~ дополняет переданную очередь
        // потомками компонента, для которого был вызван.

        comp.get_children(children);

        // Чтобы обойти дерево иерархии вложенности в глубину,
        // рекурсивно вызовем функцию обхода для каждого
        // полученного потомка.

        foreach (children[i])
            bottomup(children[i], paths);

        // Записываем полное иерархическое имя каждого компонента
        // в очередь после обхода его потомков.

        paths.push_back(comp.get_full_name());

    endfunction

endpackage
