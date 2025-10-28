# Contributing to Branch Predictor Project

Thank you for your interest in contributing to this project! This document provides guidelines for contributions.

## 🎯 Ways to Contribute

### 1. Bug Reports
- Use GitHub Issues to report bugs
- Include simulation logs and waveforms if applicable
- Describe expected vs. actual behavior
- Specify your environment (OS, tool versions)

### 2. Feature Requests
- Open an issue describing the feature
- Explain the use case and benefits
- Provide examples if possible

### 3. Code Contributions
- Fork the repository
- Create a feature branch
- Follow coding standards below
- Submit a pull request

## 📝 Coding Standards

### Verilog Style
```verilog
// Use meaningful names
reg [1:0] counter_state;  // Good
reg [1:0] cs;             // Avoid

// Add comments for complex logic
// State transition: WNT -> WT (taken branch)
counter_state <= 2'b11;

// Use consistent indentation (4 spaces)
always @(posedge clk) begin
    if (rst_n) begin
        // Reset logic
    end
end
```

### Documentation
- Update README.md for new features
- Add comments to complex functions
- Include test cases for new functionality
- Update relevant documentation files

## 🧪 Testing Requirements

All contributions must:
1. Pass existing testbenches
2. Include new tests for new features
3. Maintain or improve code coverage
4. Document test procedures

### Running Tests
```bash
# Run all tests
make test

# Run specific test
iverilog -o sim/test.out rtl/*.v tb/your_test.v
vvp sim/test.out
```

## 📊 Performance Benchmarks

If your contribution affects performance:
- Run the research testbench
- Compare before/after metrics
- Document changes in PR description

## 🔄 Pull Request Process

1. **Fork & Branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make Changes**
   - Follow coding standards
   - Add tests
   - Update documentation

3. **Commit**
   ```bash
   git add .
   git commit -m "feat: descriptive message"
   ```
   
   Use conventional commits:
   - `feat:` New feature
   - `fix:` Bug fix
   - `docs:` Documentation
   - `test:` Tests
   - `refactor:` Code refactoring

4. **Push & PR**
   ```bash
   git push origin feature/your-feature-name
   ```
   Then create a Pull Request on GitHub

5. **Review Process**
   - Maintainers will review your PR
   - Address any feedback
   - Once approved, it will be merged

## 📧 Contact

- **Issues**: Use GitHub Issues
- **Discussions**: Use GitHub Discussions
- **Email**: Create an issue for contact info

## 🙏 Recognition

Contributors will be acknowledged in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for contributing! 🎉

