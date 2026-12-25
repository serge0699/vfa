//
// Demystifying UVM: Иерархия
//
// Пакет с классами компонента, фабрики,
// coreservice и proxy-классом для ре-
// гистрации типа. Импортируется в тес-
// товом пакете. См. файл test_pkg.sv.
//

package sc_uvm_pkg;

    typedef class uvm_coreservice_t;
    typedef class uvm_object_wrapper;

    `include "uvm_object.svh"
    `include "uvm_component.svh"
    `include "uvm_test.svh"
    `include "uvm_factory.svh"
    `include "uvm_coreservice.svh"
    `include "uvm_registry.svh"

endpackage
