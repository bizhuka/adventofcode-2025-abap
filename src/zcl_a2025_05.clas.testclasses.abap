*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_05. "Class Under Test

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
            ( |3-5| )
            ( |10-14| )
            ( |16-20| )
            ( |12-18| )
            ( || )
            ( |1| )
            ( |5| )
            ( |8| )
            ( |11| )
            ( |17| )
            ( |32| ) ).
    mo_cut->init_tables( lt_input[] ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 3 ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 14 ).
  ENDMETHOD.
ENDCLASS.
