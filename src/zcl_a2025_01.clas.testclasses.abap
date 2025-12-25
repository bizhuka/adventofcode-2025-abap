*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_01. "Class Under Test

    METHODS:
      setup,

      "Test methods
      test_rotate_small_valume FOR TESTING.
ENDCLASS.


CLASS lcl_test IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_rotate_small_valume.
    mo_cut->init_tables( VALUE #(
              ( |L68| )
              ( |L30| )
              ( |R48| )
              ( |L5| )
              ( |R60| )
              ( |L55| )
              ( |L1| )
              ( |L99| )
              ( |R14| )
              ( |L82| ) ) ).

    cl_abap_unit_assert=>assert_equals(
      act = mo_cut->get_result1( )
      exp = 3 ).

    cl_abap_unit_assert=>assert_equals(
      act = mo_cut->get_result2( )
      exp = 6 ).
  ENDMETHOD.

ENDCLASS.
