//
// Demystifying UVM: Иерархия
//
// Класс компонента, от которого наследуются
// классы, представляющие собой структуру ве-
// рификационного окружения. Например driver,
// monitor, agent, sequencer и т.д.
//

class uvm_component extends uvm_object;

    // Полное иерархическое имя.

    local string m_name;

    // Указатель на родительский компонент.

    local uvm_component m_parent;

    // Ассоциативный массив, хранящий потомков компонента.
    // Ключ каждой записи - уникальное имя потомка (см. про-
    // верку в конструкторе). Значение - указатель на потомка.

    local uvm_component m_children[string];

    // Конструктор сохраняет имя, родителя, формирует полное
    // иерархическое имя и, если родитель не равен null, до-
    // бавляет компонент в массив потомков его иерархического
    // родителя.

    function new(string name, uvm_component parent);

        // Вызываем ~super.new(name)~, чтобы сохранить имя.

        super.new(name);

        // Инициализируем указатель на родителя.

        m_parent = parent;

        // Формируем полное иерархическое имя.

        if (parent == null)
            m_name = get_name();
        else begin

            // Если имя уже занято, останавливаем симуляцию
            // при помощи ~$fatal()~.

            if (parent.m_children.exists(name))
                $fatal(1, "CLDEXT: '%s' already has child '%s'",
                       parent.get_full_name(), name);

            // Добавляем к полному иерархическому имени родителя
            // точку и имя потомка. Именно так формируется стро-
            // ка полного иерархического имени в UVM.

            m_name = {parent.get_full_name(), ".", get_name()};

            // Добавляем сами себя в массив потомков родителя.
            // Ключом служит имя ~name~.

            parent.m_children[name] = this;

        end
    
    endfunction

    // Метод получения полного иерархического имени.

    virtual function string get_full_name();
        return m_name;
    endfunction

    // Метод получения указателя на родителя.

    virtual function uvm_component get_parent();
        return m_parent;
    endfunction

    // Метод получения количества потомков.

    function int get_num_children();
        return m_children.num();
    endfunction

    // Метод получения указателя на потомка по имени.

    function uvm_component get_child(string name);
        if (m_children.exists(name))
            return m_children[name];
        $warning("NOCHILD: '%s' is not a child of '%s'", name, get_full_name());
        return null;
    endfunction

    //
    // Метод получения потомков.
    //
    // Он принимает очередь типа ~uvm_component~ по ссылке и
    // дополняет её указателями на потомков,
    // сохраняя уже находящиеся в очереди элементы.
    //

    function void get_children(ref uvm_component children[$]);
        foreach (m_children[name])
            children.push_back(m_children[name]);
    endfunction

endclass
