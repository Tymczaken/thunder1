

run_test:
	venv/bin/riscof --verbose debug run --suite riscv-arch-test/riscv-test-suite/rv32i_m/ --env riscv-arch-test/riscv-test-suite/env/

create_venv:
	python -m venv venv
	venv/bin/pip install riscof
	venv/bin/riscof --verbose info arch-test --clone

