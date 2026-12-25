//
// Demystifying UVM: Иерархия
//
// Класс объекта.
//

class uvm_object;

    // Имя.

    local string m_leaf_name;

    // Конструктор. Сохраняет имя.

    function new(string name = "");
        m_leaf_name = name;
    endfunction

    // Метод ~set_name()~ записывает ~m_leaf_name~.

    virtual function void set_name(string name);
        m_leaf_name = name;
    endfunction

    // Метод ~get_name()~ читает ~m_leaf_name~.

    virtual function string get_name();
        return m_leaf_name;
    endfunction

    //
    // Метод получения полного иерархического имени.
    //
    // Объект к дереву иерархии вложенности не привязан,
    // поэтому данный метод возвращает его имя
    // через ~get_name()~.
    //

    virtual function string get_full_name();
        return get_name();
    endfunction

endclass
