<a id="demystifying-uvm-иерархия"></a>

# Demystifying UVM: Иерархия

- [Demystifying UVM: Иерархия](#demystifying-uvm-иерархия)
  - [Вступление](#вступление)
    - [Цикл статей Demystifying UVM](#цикл-статей-demystifying-uvm)
    - [Необходимые знания](#необходимые-знания)
  - [Вспоминаем о фабрике](#вспоминаем-о-фабрике)
    - [Что разобрали ранее](#что-разобрали-ранее)
    - [Тайна пустого конструктора](#тайна-пустого-конструктора)
  - [Объекты и компоненты](#объекты-и-компоненты)
  - [Класс объекта](#класс-объекта)
  - [Два типа иерархии](#два-типа-иерархии)
  - [Иерархия вложенности](#иерархия-вложенности)
  - [Реализуем иерархию вложенности](#реализуем-иерархию-вложенности)
    - [Дополним класс объекта](#дополним-класс-объекта)
    - [Дополним класс компонента](#дополним-класс-компонента)
    - [О получении потомков](#о-получении-потомков)
    - [Связываем компоненты](#связываем-компоненты)
    - [Минимальный пример](#минимальный-пример)
    - [Антипаттерн](#антипаттерн)
  - [Запуск примеров](#запуск-примеров)
    - [Собираем иерархию вложенности](#собираем-иерархию-вложенности)
    - [Обходим иерархию вложенности](#обходим-иерархию-вложенности)
    - [Команды и результаты](#команды-и-результаты)
      - [QuestaSim](#questasim)
      - [Verilator](#verilator)
      - [Результаты](#результаты)
  - [To be continued...](#to-be-continued)

<a id="вступление"></a>

## Вступление

<a id="цикл-статей-demystifying-uvm"></a>

### Цикл статей Demystifying UVM

Доброго времени суток, дорогие читатели! Это третья статья цикла статей Demystifying UVM. В [первой](https://serge0699.github.io/vfa/articles/uvm_factory_0/) и [второй](https://serge0699.github.io/vfa/articles/uvm_factory_1/) статьях мы разобрали, как фабрика создаёт компоненты. В данной же статье рассмотрим, как строится иерархия вложенности верификационного окружения, как формируются полные иерархические имена компонентов и как эффективно взаимодействовать с иерархией вложенности.

<a id="необходимые-знания"></a>

### Необходимые знания

Для освоения материала читателю необходимы следующие знания:

- классы и наследование в SystemVerilog.
- очереди и ассоциативные массивы.
- ключевые слова `local`, `protected`, `virtual`.
- статические методы классов.

<a id="вспоминаем-о-фабрике"></a>

## Вспоминаем о фабрике

<a id="что-разобрали-ранее"></a>

### Что разобрали ранее

[В первой](https://serge0699.github.io/vfa/articles/uvm_factory_0/) статье мы разобрали регистрацию пользовательского типа и доступ к фабрике через класс сервисов UVM. [Во второй](https://serge0699.github.io/vfa/articles/uvm_factory_1/) проследили, как фабрика выбирает тип компонента с учётом переопределений и как класс регистрации вызывает конструктор выбранного типа.

![](./pic/factory_route.png)

<a id="тайна-пустого-конструктора"></a>

### Тайна пустого конструктора

В предыдущих статьях мы определили, что **вызов `type_id::create()` приводит к вызову конструктора `new()`**.

Конструктор пользовательского компонента передаёт аргументы `name` и `parent` в конструктор базового класса при помощи `super.new(name, parent)`. В данной статье разберём, где используются эти аргументы и как они связаны со структурой верификационного окружения.

Вспомним, что в предыдущей статье конструктор в файле [`src/uvm/uvm_component.svh`](https://github.com/serge0699/vfa/blob/master/articles/uvm_factory_1/src/uvm/uvm_component.svh) был пустым:

```verilog
class uvm_component;
    ...
    function new(string name, uvm_component parent);
    endfunction
    ...
endclass
```

<a id="объекты-и-компоненты"></a>

## Объекты и компоненты

**Компоненты** образуют структуру верификационного окружения. Для передачи элементарных порций данных между компонентами используют **объекты**. Типичные случаи такой передачи: от монитора в табло и от последовательности через секвенсер в драйвер. При этом сама последовательность тоже является объектом: она создаёт и передаёт другие объекты — транзакции (элементы последовательности).

![](./pic/monitor_scoreboard.png)

На схеме выше голубые прямоугольники — транзакции, которые из монитора попадают в табло, а зелёные — компоненты.

Компоненты верификационного окружения создаются при помощи конструктора `new()`, который вызывается в цепочке `type_id::create()`, разобранной во [второй статье о фабрике](https://serge0699.github.io/vfa/articles/uvm_factory_1/). После сборки структура UVM-окружения остаётся неизменной до конца симуляции. Именно в этом смысле структуру окружения называют статической. Компоненты не удаляют и не переносят, несмотря на то, что SystemVerilog и позволяет производить создание и уничтожение объектов классов в ходе симуляции.

В предыдущих статьях мы обходились без базового класса объекта, теперь же введём его в наше повествование.

<a id="класс-объекта"></a>

## Класс объекта

Для объекта объявим базовый класс `uvm_object`. Пока оставим в нём только пустой конструктор:

```verilog
class uvm_object;

    function new(string name = "");
    endfunction

endclass
```

Класс `uvm_component` будем наследовать от `uvm_object`. Далее разберём, для чего это нужно и какие поля и методы компонент получает от объекта.

<a id="два-типа-иерархии"></a>

## Два типа иерархии

**Иерархия наследования** отражает связь между типами классов и задаётся при их объявлении при помощи ключевого слова `extends`.

**Иерархия вложенности** отражает расположение компонентов друг относительно друга в верификационном окружении и определяется связями, которые формируются кодом библиотеки UVM.

Иерархии наследования и вложенности визуально можно представить различными способами. На изображении ниже слева в виде структурной схемы показана иерархия вложенности, справа в виде диаграммы — иерархия наследования.

![](./pic/hierarchy.png)

Все три типа на изображении выше с точки зрения иерархии наследования являются потомками `uvm_component`:

```verilog
class my_comp_2 extends uvm_component;
    ...
endclass

class my_comp_1 extends uvm_component;
    ...
endclass

class my_comp_0 extends uvm_component;
    ...
endclass
```

Далее подробнее поговорим об иерархии вложенности.

<a id="иерархия-вложенности"></a>

## Иерархия вложенности

Важно понимать, что иерархия вложенности изначально изображается в виде структурной схемы или подобных ей представлений. То, как такая иерархия будет реализована в коде, определяет инженер.

**На структурной схеме верификационного окружения компонент, изображённый внутри другого, является вложенным в него**. В данном контексте можно сказать, что вложенный компонент является потомком, а ближайший компонент, внутри которого он изображён, — его родителем.

При проектировании верификационных окружений соблюдают правило: **указатель на потомка в иерархии вложенности объявляется в классе родителя.**

Дополним согласно правилу код из [предыдущего раздела](#два-типа-иерархии):

```verilog
class my_comp_2 extends uvm_component;
    ...
endclass

class my_comp_1 extends uvm_component;
    ...
    my_comp_2 c2_1;
    my_comp_2 c2_2;
    ...
endclass

class my_comp_0 extends uvm_component;
    ...
    my_comp_1 c1;
    my_comp_2 c2;
    ...
endclass
```

С точки зрения иерархии вложенности компоненты `c1` и `c2` являются потомками `c0`. Компоненты `c2_1` и `c2_2` являются потомками `c1`.

В данной статье рассмотрим и реализуем механизмы, которые используются в библиотеке UVM для формирования связей иерархии вложенности, отражающих расположение компонентов друг относительно друга.

<a id="реализуем-иерархию-вложенности"></a>

## Реализуем иерархию вложенности

<a id="дополним-класс-объекта"></a>

### Дополним класс объекта

В классе `uvm_object` из файла [`src/uvm/uvm_object.svh`](https://github.com/serge0699/vfa/blob/master/articles/uvm_hierarchy/src/uvm/uvm_object.svh) добавим поле `m_leaf_name` и методы `set_name()`, `get_name()` и `get_full_name()`.

```verilog
class uvm_object;

    local string m_leaf_name;

    function new(string name = "");
        m_leaf_name = name;
    endfunction

    virtual function void set_name(string name);
        m_leaf_name = name;
    endfunction

    virtual function string get_name();
        return m_leaf_name;
    endfunction

    virtual function string get_full_name();
        return get_name();
    endfunction

endclass
```

Поле `m_leaf_name` хранит **имя** экземпляра компонента, которое передаётся в конструктор. Метод `get_name()` используется для получения имени. Метод `set_name()` записывает имя.

Обратим особое внимание на `get_full_name()`. У компонента этот метод будет возвращать **полное иерархическое имя**, которое отражает его положение в иерархии вложенности. Объекты к дереву иерархии вложенности не привязаны, поэтому в `uvm_object` метод возвращает его имя через `get_name()`.

<a id="дополним-класс-компонента"></a>

### Дополним класс компонента

Вернёмся к `uvm_component` из файла [`src/uvm/uvm_component.svh`](https://github.com/serge0699/vfa/blob/master/articles/uvm_hierarchy/src/uvm/uvm_component.svh). Имя уже хранится в поле `m_leaf_name`, которое наследуется от класса объекта.

Для поддержки формирования связей иерархии вложенности добавим поле полного иерархического имени, поле для хранения указателя на родителя и поле для хранения указателей на потомков.

```verilog
class uvm_component extends uvm_object;
    ...
    local string m_name;
    local uvm_component m_parent;
    local uvm_component m_children[string];

    function new(string name, uvm_component parent);
        ...
    endfunction

    virtual function string get_full_name();
        return m_name;
    endfunction

    virtual function uvm_component get_parent();
        return m_parent;
    endfunction

    function int get_num_children();
        return m_children.num();
    endfunction

    function uvm_component get_child(string name);
        ...
    endfunction

    function void get_children(ref uvm_component children[$]);
        ...
    endfunction
    ...
endclass
```

В поле `m_name` хранится полное иерархическое имя. Поле `m_parent` хранит указатель на родителя. `m_children` — ассоциативный массив указателей на потомков. Ключом каждой записи служит имя потомка.

Сразу зафиксируем, что **имена потомков одного родителя должны быть уникальными**. Иными словами, у одного родителя не должно существовать потомков с одинаковыми именами. Такое ограничение позволит нам избежать перезаписи элементов массива `m_children` и гарантирует уникальность полных иерархических имён в окружении. Необходимая встроенная проверка будет разобрана в разделе ["Связываем компоненты"](#связываем-компоненты).

Методы компонента дают доступ к связям иерархии вложенности:

- `get_full_name()` возвращает полное иерархическое имя.
- `get_parent()` возвращает указатель на родителя.
- `get_num_children()` возвращает число потомков.
- `get_child()` возвращает указатель на потомка с переданным именем.
- `get_children()` добавляет всех потомков в переданную очередь.

<a id="о-получении-потомков"></a>

### О получении потомков

Обратим внимание на метод `get_children()`. Он принимает очередь элементов типа `uvm_component` по ссылке и дополняет её указателями на потомков, сохраняя уже находящиеся в очереди элементы.

```verilog
class uvm_component extends uvm_object;
    ...
    function void get_children(ref uvm_component children[$]);
        foreach (m_children[name])
            children.push_back(m_children[name]);
    endfunction
    ...
endclass
```

Данный метод потребуется нам при [обходе иерархии вложенности](#обходим-иерархию-вложенности).

<a id="связываем-компоненты"></a>

### Связываем компоненты

Чтобы построить связи иерархии вложенности, конструктор каждого пользовательского компонента должен передать `name` и `parent` в конструктор базового класса при помощи `super.new(name, parent)`. Так имя и указатель на родителя доходят до конструктора `uvm_component`, который создаст все необходимые связи и сформирует полное иерархическое имя.

Исследуем конструктор класса `uvm_component`. Перво-наперво в нём вызывается `super.new(name)`, чтобы сохранить имя. Затем присваиваем указатель на родителя `m_parent`. Далее формируем полное иерархическое имя `m_name`. И наконец, если родитель есть, добавляем сами себя в массив потомков родителя `m_children`.

Проанализируйте код ниже. Внимательно прочитайте комментарии, а также **обратите внимание на проверку уникальности имени потомка** с идентификатором `CLDEXT`.

```verilog
class uvm_component extends uvm_object;
    ...
    function new(string name, uvm_component parent);
        super.new(name);
        ...
        
        // Инициализируем указатель на родителя.

        m_parent = parent;

        // Формируем полное иерархическое имя.

        if (parent == null)
            m_name = get_name();
        else begin

            // Проверяем имя на дубликаты.

            if (parent.m_children.exists(name))
                $fatal(1, "CLDEXT: '%s' already has child '%s'",
                       parent.get_full_name(), name);

            // Формируем полное иерархическое имя.

            m_name = {parent.get_full_name(), ".", get_name()};

            // Добавляем себя в массив потомков родителя.

            parent.m_children[name] = this;

        end
        ...
    endfunction
    ...
endclass
```

<a id="минимальный-пример"></a>

### Минимальный пример

Рассмотрим простейшую иерархию вложенности, где экземпляр компонента `c1` вложен в `c0`. Разберём, как формируется полное иерархическое имя для `c1`.

При создании `c0` передаём `null` вторым аргументом в `type_id::create()`, так как у `c0` нет родителя в иерархии вложенности (он создаётся в модуле верхнего уровня). При вызове метода `build()` компонента `c0` инициализируется указатель `c1`. Обратите внимание, что в качестве указателя на родителя передаётся `this`.

```verilog
module tb_minimal;

    import sc_uvm_pkg::*;

    `include "uvm_object_defines.svh"

    class my_comp_1 extends uvm_component;

        `uvm_component_utils(my_comp_1)

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

    endclass

    class my_comp_0 extends uvm_component;

        `uvm_component_utils(my_comp_0)

        my_comp_1 c1;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build();
            c1 = my_comp_1::type_id::create("c1", this);
        endfunction

    endclass

    my_comp_0 c0;

    initial begin
        c0 = my_comp_0::type_id::create("c0", null);
        c0.build();
    end

endmodule
```

![](./pic/component_parent_m_parent.png)

Фабрика вызывает конструктор компонента с именем и указателем на родителя, переданными в `type_id::create()`. Вызов `super.new(name, parent)` передаёт имя и родителя в `uvm_component`. Конструктор инициализирует `m_parent` и добавляет к полному иерархическому имени родителя точку и имя потомка.

Передача `this` в качестве иерархического родителя при создании потомка является основным шаблоном выстраивания связей иерархии вложенности. Такой подход вместе с объявлением указателя в теле родителя позволяет формировать полные иерархические имена, которые корректно отражают [вложенность компонентов](#иерархия-вложенности).

При передаче `this` поле `m_parent` начинает указывать на компонент, в котором содержится указатель его потомка. Полное иерархическое имя потомка `m_name` при этом содержит полное иерархическое имя родителя, а сам потомок добавляется в массив потомков родителя `m_children`.

<a id="антипаттерн"></a>

### Антипаттерн

Смоделируем ситуацию, где `c0` и `c1` будут созданы в модуле верхнего уровня. При этом при создании `c1` передадим `c0` в качестве родителя в иерархии вложенности.

```verilog
module tb_antipattern;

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

    my_comp_0 c0;
    my_comp_1 c1;

    initial begin
        c0 = my_comp_0::type_id::create("c0", null);
        c1 = my_comp_1::type_id::create("c1", c0);
        $display("%s", c1.get_full_name()); // c0.c1
    end

endmodule
```

![](./pic/component_parent_antipattern_m_parent.png)

Полное иерархическое имя `c0.c1` показывает, что `c1` является потомком `c0` в иерархии вложенности. Поле `m_parent` компонента `c1` также указывает на `c0`. Однако указатель `c1` объявлен в модуле верхнего уровня, что не соответствует правилу из раздела ["Иерархия вложенности"](#иерархия-вложенности), согласно которому его следовало объявить в классе `my_comp_0`.

<a id="запуск-примеров"></a>

## Запуск примеров

<a id="собираем-иерархию-вложенности"></a>

### Собираем иерархию вложенности

Вернёмся к иерархии вложенности компонентов из разделов ["Два типа иерархии"](#два-типа-иерархии) и ["Иерархия вложенности"](#иерархия-вложенности). Она показана слева на изображении.

![](./pic/hierarchy.png)

Для полной реализации объявим три класса в [`src/test/test_pkg.sv`](https://github.com/serge0699/vfa/blob/master/articles/uvm_hierarchy/src/test/test_pkg.sv) и зарегистрируем их в фабрике. У `my_comp_2` нет иерархических потомков, в теле класса объявлен только конструктор.

```verilog
class my_comp_2 extends uvm_component;

    `uvm_component_utils(my_comp_2)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass
```

Класс `my_comp_1` инициализирует два экземпляра компонентов `my_comp_2`. В `create()` передаёт имя и `this` в качестве указателя на родителя.

```verilog
class my_comp_1 extends uvm_component;

    `uvm_component_utils(my_comp_1)

    my_comp_2 c2_1;
    my_comp_2 c2_2;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build();
        c2_1 = my_comp_2::type_id::create("c2_1", this);
        c2_2 = my_comp_2::type_id::create("c2_2", this);
    endfunction

endclass
```

Класс `my_comp_0` создаёт компоненты `c1` и `c2` с именами и уже ставшим классикой `this`, затем вызывает `c1.build()`, чтобы собрать иерархию вложенности компонента `c1`.

```verilog
class my_comp_0 extends uvm_component;

    `uvm_component_utils(my_comp_0)

    my_comp_1 c1;
    my_comp_2 c2;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build();
        c1 = my_comp_1::type_id::create("c1", this);
        c2 = my_comp_2::type_id::create("c2", this);
        c1.build();
    endfunction

endclass
```

Обратите внимание, что имя экземпляру компонента даётся такое же, как и название переменной, которая хранит указатель на него. В классе `my_comp_0`, например, указатель `c1` при инициализации получает имя `"c1"`, указатель `c2` — `"c2"`. Такой подход является хорошей практикой.

В модуле `tb_hierarchy` в файле [`src/test/tb_hierarchy.sv`](https://github.com/serge0699/vfa/blob/master/articles/uvm_hierarchy/src/test/tb_hierarchy.sv) создадим `c0` с родителем `null` и соберём дерево иерархии вложенности при помощи вызова `build()` для экземпляра верхнего уровня. Явно "достучимся" до каждого компонента по иерархии и вызовем `get_full_name()`.

```verilog
module tb_hierarchy;

    import sc_uvm_pkg::*;
    import test_pkg::*;

    initial begin

        my_comp_0 c0;

        c0 = my_comp_0::type_id::create("c0", null);
        c0.build();

        $display("%s", c0        .get_full_name());
        $display("%s", c0.c1     .get_full_name());
        $display("%s", c0.c1.c2_1.get_full_name());
        $display("%s", c0.c1.c2_2.get_full_name());
        $display("%s", c0.c2     .get_full_name());

        $finish();

    end

endmodule
```

Полные иерархические имена отражают положение экземпляров компонентов в дереве иерархии вложенности. Например, `c0.c2` находится в `c0`, а `c2_1` вложен в `c1`, который вложен в `c0`. Оба экземпляра созданы из класса `my_comp_2`.

| Экземпляр |    Класс    | Полное иерархическое имя |
| :-------: | :---------: | :----------------------: |
|    `c0`   | `my_comp_0` |           `c0`           |
|    `c1`   | `my_comp_1` |         `c0.c1`          |
|   `c2_1`  | `my_comp_2` |       `c0.c1.c2_1`       |
|   `c2_2`  | `my_comp_2` |       `c0.c1.c2_2`       |
|    `c2`   | `my_comp_2` |         `c0.c2`          |

Для вывода полных иерархических имён нам потребовалось вручную вызывать соответствующий метод каждого экземпляра компонента. Если изменится иерархия вложенности, то потребуется обновить пути к компонентам, положение которых изменилось. Однако существуют универсальные варианты!

<a id="обходим-иерархию-вложенности"></a>

### Обходим иерархию вложенности

Метод `get_children()`, подробно разобранный в разделе ["О получении потомков"](#о-получении-потомков), дополняет переданную очередь потомками компонента, для которого был вызван.

Используем данный метод в функциях обхода иерархии сверху вниз и снизу вверх. Для этого добавим в файл [`src/test/test_pkg.sv`](https://github.com/serge0699/vfa/blob/master/articles/uvm_hierarchy/src/test/test_pkg.sv) методы `topdown()` и `bottomup()` соответственно.

Метод `topdown()` записывает полное иерархическое имя каждого компонента в очередь перед рекурсивным вызовом для его потомков.

```verilog
package test_pkg;
    ...
    function automatic void topdown(uvm_component comp, ref string paths[$]);
        uvm_component children[$];
        paths.push_back(comp.get_full_name());
        comp.get_children(children);
        foreach (children[i])
            topdown(children[i], paths);
    endfunction
    ...
endpackage
```

Метод `bottomup()` записывает полное иерархическое имя каждого компонента в очередь после рекурсивного вызова для его потомков.

```verilog
package test_pkg;
    ...
    function automatic void bottomup(uvm_component comp, ref string paths[$]);
        uvm_component children[$];
        comp.get_children(children);
        foreach (children[i])
            bottomup(children[i], paths);
        paths.push_back(comp.get_full_name());
    endfunction
    ...
endpackage
```

На схеме слева показан обход `topdown()`, справа — `bottomup()`.

![](./pic/hierarchy_traversal.gif)

В модуле `tb_traversal` в файле [`src/test/tb_traversal.sv`](https://github.com/serge0699/vfa/blob/master/articles/uvm_hierarchy/src/test/tb_traversal.sv) соберём дерево иерархии вложенности из [предыдущего примера](#собираем-иерархию-вложенности) и вызовем `topdown()` и `bottomup()` для компонента верхнего уровня `c0`.

```verilog
module tb_traversal;

    import sc_uvm_pkg::*;
    import test_pkg::*;

    initial begin

        my_comp_0 c0;

        c0 = my_comp_0::type_id::create("c0", null);
        c0.build();

        begin
            string paths[$];
            topdown(c0, paths);
            $display("Topdown:");
            foreach (paths[i]) begin
                $display("%s", paths[i]);
            end
        end

        begin
            string paths[$];
            bottomup(c0, paths);
            $display("Bottomup:");
            foreach (paths[i]) begin
                $display("%s", paths[i]);
            end
        end

        $finish();

    end

endmodule
```

<a id="команды-и-результаты"></a>

### Команды и результаты

Команды выполняются из каталога `src`. Скрипты сохраняют артефакты симуляции в `src/out`.

#### QuestaSim

```bash
./run_questa.sh tb_hierarchy
./run_questa.sh tb_traversal
```

#### Verilator

```bash
./run_verilator.sh tb_hierarchy
./run_verilator.sh tb_traversal
```

<a id="результаты"></a>

#### Результаты

Модуль верхнего уровня `tb_hierarchy` выводит полные иерархические имена компонентов в порядке вызовов `$display()`.

```
c0
c0.c1
c0.c1.c2_1
c0.c1.c2_2
c0.c2
```

В модуле верхнего уровня `tb_traversal` каждый обход выводит пять полных иерархических имён. Порядок вывода совпадает с направлением обхода.

Результат `topdown()`:

```
c0
c0.c1
c0.c1.c2_1
c0.c1.c2_2
c0.c2
```

Результат `bottomup()`:

```
c0.c1.c2_1
c0.c1.c2_2
c0.c1
c0.c2
c0
```

## To be continued...

Вот и подошла к своему логическому завершению третья статья цикла Demystifying UVM. В ней мы разобрали два типа иерархии, выяснили, как строится иерархия вложенности верификационного окружения и как она связана с аргументами конструктора компонента. Также изучили подход к построению полного иерархического имени компонента и два способа обхода иерархии вложенности.

О чём же будет следующая статья? Фазы? TLM? Следите за обновлениями в Telegram-канале автора [Verification For All (VFA)](https://t.me/verif_for_all)!

Всего вам наилучшего, дорогие читатели!
