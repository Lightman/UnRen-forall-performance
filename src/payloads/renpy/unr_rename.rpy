# Made by (SM) aka JoeLurmel @ f95zone.to

init 999 python:
    import re

    # Placeholders replaced before execution
    OLD = "oldname"
    NEW = "newname"

    def _case_like(s, model):
        # Align the case of s with that of model (upper, Title, lower)
        if model.isupper():
            return s.upper()
        elif model[:1].isupper() and model[1:].islower():
            return s.capitalize() if s.isupper() else (s[:1].upper() + s[1:])
        else:
            return s.lower()

    def _build_replacer(old, new):
        if not old:
            return None
        o_esc = re.escape(old)
        f_old = old[:1]
        f_new = new[:1]
        if len(old) >= 2 and len(new) >= 2:
            s_old = old[1:2]
            s_new = new[1:2]
            pat = re.compile(
                r"\b(?:(" + re.escape(f_old) + r")(" + re.escape(s_old) + r")-(" + o_esc + r")|"
                + r"(" + re.escape(f_old) + r")-(" + o_esc + r")|"
                + r"(" + o_esc + r"))\b",
                re.IGNORECASE,
            )
            def repl(m):
                if m.group(1) is not None:
                    n1 = f_new.upper() if m.group(1).isupper() else f_new.lower()
                    n2 = s_new.upper() if m.group(2).isupper() else s_new.lower()
                    return "{0}{1}-{2}".format(n1, n2, _case_like(new, m.group(3)))
                elif m.group(4) is not None:
                    n1 = f_new.upper() if m.group(4).isupper() else f_new.lower()
                    return "{0}-{1}".format(n1, _case_like(new, m.group(5)))
                else:
                    return _case_like(new, m.group(6))
        elif len(new) >= 1:
            pat = re.compile(
                r"\b(?:(" + re.escape(f_old) + r")-(" + o_esc + r")|(" + o_esc + r"))\b",
                re.IGNORECASE,
            )
            def repl(m):
                if m.group(1) is not None:
                    n1 = f_new.upper() if m.group(1).isupper() else f_new.lower()
                    return "{0}-{1}".format(n1, _case_like(new, m.group(2)))
                else:
                    return _case_like(new, m.group(3))
        else:
            pat = re.compile(r"\b(" + o_esc + r")\b", re.IGNORECASE)
            def repl(m):
                return ""
        return (pat, repl)

    _unren_replacer = _build_replacer(OLD, NEW)
    _unren_prev_replace_text = config.replace_text

    def replace_text(t):
        if _unren_prev_replace_text is not None:
            t = _unren_prev_replace_text(t)
        if _unren_replacer is not None:
            t = _unren_replacer[0].sub(_unren_replacer[1], t)
        return t

    config.replace_text = replace_text
    del _build_replacer, replace_text
