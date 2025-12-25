*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_09. "Class Under Test

    METHODS:
      setup,

      "Test methods
      test_1  FOR TESTING.
ENDCLASS.


CLASS lcl_test IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_1.
    DATA(lt_input) = VALUE string_table(
      ( |7,1| )
      ( |11,1| )
      ( |11,7| )
      ( |9,7| )
      ( |9,5| )
      ( |2,5| )
      ( |2,3| )
      ( |7,3| ) ).

    mo_cut->init_tables( lt_input[] ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 50 ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 24 ).
  ENDMETHOD.
ENDCLASS.
