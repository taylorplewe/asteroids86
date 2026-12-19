if ~ defined struct_h
struct_h:


macro struct name, values&
      esc virtual at 0
          name name
          sizeof.name = $
      esc end virtual
      esc struc name values
          label . : .structend - .
end macro

macro ends!
      .structend:
      esc end struc
end macro


end if
