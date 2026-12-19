if ~ defined enum_h
enum_h:


enum_val = 0
macro enum name*
    enum_val = 0
    name:
        esc namespace name
end macro
macro emem field*, value=enum_val
    field = value
    enum_val = value
    enum_val = enum_val + 1
end macro
macro ende
    esc end namespace
end macro


end if
