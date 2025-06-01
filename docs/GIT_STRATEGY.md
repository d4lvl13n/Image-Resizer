# Git Strategy & Development Workflow
**WebP Optimizer - Clean Development Process**

---

## 📋 Document Information
- **Version**: 1.0
- **Created**: January 2025
- **Last Updated**: January 2025
- **Developer**: [Your Name]
- **Status**: Active Development Strategy

## 🎯 Strategy Overview

This git strategy separates **refactoring work** from **feature development** to maintain code quality while enabling rapid iteration. The approach is designed for solo development with future team scaling in mind.

**Core Principle**: Keep refactoring and features separate to ensure stable releases and clear change tracking.

## 🌳 Branching Strategy

### **Main Branches**

#### 1. **`main`** - Production Ready Code
- **Purpose**: Always deployable, stable code
- **Protection**: No direct commits, PRs only
- **Deployment**: App Store releases come from here
- **Merge Strategy**: Squash merge from `develop`

#### 2. **`develop`** - Integration Branch  
- **Purpose**: Latest development changes, pre-release testing
- **Protection**: No direct commits for major changes
- **Testing**: All features tested here before `main`
- **Merge Strategy**: Regular merge from feature branches

### **Working Branches**

#### 3. **Feature Branches** - New Functionality
```bash
feature/avif-support
feature/folder-watching
feature/api-endpoints
feature/ios-companion
```
- **Naming**: `feature/short-description`
- **Purpose**: New product features and capabilities
- **Base**: Branch from `develop`
- **Merge**: PR to `develop` after review

#### 4. **Refactor Branches** - Technical Debt
```bash
refactor/contentview-breakup
refactor/viewmodel-implementation
refactor/service-layer
refactor/error-handling
```
- **Naming**: `refactor/component-or-area`
- **Purpose**: Code quality improvements, architecture changes
- **Base**: Branch from `develop`
- **Merge**: PR to `develop` after testing

#### 5. **Fix Branches** - Bug Fixes
```bash
fix/memory-leak-batch-processing
fix/comparison-view-crash
fix/settings-not-saving
```
- **Naming**: `fix/specific-issue`
- **Purpose**: Bug fixes and critical issues
- **Base**: Branch from `develop` (or `main` for hotfixes)
- **Merge**: PR to target branch

#### 6. **Release Branches** - Preparation
```bash
release/v1.0.0
release/v1.1.0
```
- **Naming**: `release/vX.Y.Z`
- **Purpose**: Final testing and preparation for App Store
- **Base**: Branch from `develop`
- **Merge**: To both `main` and `develop`

## 📝 Commit Message Conventions

### **Format Structure**
```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### **Types**

#### **REFACTOR** - Technical Debt Work
```bash
refactor(contentview): extract processing interface component
refactor(architecture): implement MVVM with view models
refactor(services): create image processing service layer
refactor(tests): add unit tests for optimization logic
```

#### **FEAT** - New Features
```bash
feat(formats): add AVIF output support
feat(automation): implement folder watching
feat(ui): add advanced comparison tools
feat(api): create REST API endpoints
```

#### **FIX** - Bug Fixes
```bash
fix(memory): resolve memory leak in batch processing
fix(ui): fix comparison view crash on large images
fix(settings): ensure user preferences persist correctly
```

#### **PERF** - Performance Improvements
```bash
perf(processing): optimize batch processing for 1000+ images
perf(ui): improve responsiveness during large operations
perf(memory): reduce memory usage for image comparison
```

#### **DOCS** - Documentation
```bash
docs(readme): update installation instructions
docs(api): add comprehensive API documentation
docs(architecture): document new service layer design
```

#### **TEST** - Testing
```bash
test(services): add unit tests for image processing
test(integration): add end-to-end workflow tests
test(performance): add benchmarking for batch operations
```

### **Scope Guidelines**
- **contentview**: Main interface refactoring
- **architecture**: Overall system design changes
- **services**: Business logic and service layer
- **ui**: User interface components
- **processing**: Image processing logic
- **api**: API development
- **tests**: Testing infrastructure
- **docs**: Documentation updates

## 🚀 Development Workflow by Phase

### **Phase 1: Foundation (Month 1)**
*Focus: Critical refactoring and technical debt*

#### Week 1-2: Architecture Refactoring
```bash
# Start refactoring work
git checkout develop
git pull origin develop
git checkout -b refactor/contentview-breakup

# Work on breaking up ContentView
# ... make changes ...

git add .
git commit -m "refactor(contentview): extract hero interface component

- Move hero interface logic to separate HeroInterfaceView
- Reduce ContentView size by 200 lines
- Improve component reusability and testability"

# Continue with more commits
git commit -m "refactor(contentview): extract processing interface

- Create ProcessingInterfaceView component
- Move processing controls and status display
- Add proper state management"

# Push and create PR
git push origin refactor/contentview-breakup
# Create PR to develop
```

#### Week 3-4: Service Layer & Testing
```bash
# Separate branch for service layer
git checkout -b refactor/service-layer

git commit -m "refactor(services): create image processing service

- Extract image processing logic from views
- Implement proper async/await patterns
- Add cancellation support for long operations"

git commit -m "test(services): add comprehensive unit tests

- Test image processing service functionality
- Add error handling test cases
- Implement performance benchmarks"
```

### **Phase 2: Features & Polish (Month 2)**
*Focus: New features and professional polish*

#### New Features Development
```bash
# Feature development
git checkout -b feature/avif-support

git commit -m "feat(formats): add AVIF encoding support

- Research and implement libavif integration
- Add AVIF format option to UI
- Update export logic for AVIF files"

git commit -m "feat(formats): add format recommendation engine

- AI suggests optimal format per image type
- Display format recommendations in UI
- Update presets to include format preferences"
```

#### UI/UX Improvements
```bash
git checkout -b refactor/design-system

git commit -m "refactor(ui): implement design system

- Create consistent color palette and typography
- Standardize spacing and component styling
- Improve visual hierarchy and accessibility"
```

### **Phase 3: Launch Preparation (Month 3)**
*Focus: Launch features and quality assurance*

#### Launch Features
```bash
git checkout -b feature/monetization

git commit -m "feat(subscription): implement trial and subscription logic

- Add 14-day trial functionality
- Integrate with StoreKit 2
- Create subscription status tracking"
```

#### Release Preparation
```bash
git checkout -b release/v1.0.0

git commit -m "release(v1.0.0): prepare for app store submission

- Update version numbers and build settings
- Final testing and quality assurance
- App Store metadata and assets preparation"
```

## 🔄 Branch Management Rules

### **Refactoring Rules**
1. **Single Responsibility**: One refactoring goal per branch
2. **No New Features**: Refactor branches should not add functionality
3. **Test Coverage**: Must maintain or improve test coverage
4. **Backward Compatibility**: Don't break existing functionality
5. **Documentation**: Update code documentation for architectural changes

### **Feature Rules**
1. **Complete Features**: Each branch should implement complete functionality
2. **User Value**: Every feature should provide clear user value
3. **Testing**: Include tests for new functionality
4. **Documentation**: Update user documentation if needed
5. **Dependencies**: Minimize dependencies on other feature branches

### **Merge Requirements**
```bash
# Before merging any branch:
1. All tests pass
2. No linting errors
3. Manual testing completed
4. Code review (self-review for solo development)
5. Documentation updated
```

## 📊 Quality Gates

### **Pre-Merge Checklist**

#### For Refactoring Branches
- [ ] No functionality regressions
- [ ] Performance maintained or improved
- [ ] Test coverage maintained or increased
- [ ] Code complexity reduced
- [ ] Documentation updated

#### For Feature Branches
- [ ] Feature works as specified
- [ ] All edge cases handled
- [ ] Performance impact assessed
- [ ] User experience tested
- [ ] Documentation created

#### For All Branches
- [ ] SwiftLint passes with no warnings
- [ ] All unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed
- [ ] Commit messages follow conventions

## 🏷️ Tagging Strategy

### **Release Tags**
```bash
# Version format: vMAJOR.MINOR.PATCH
v1.0.0    # Initial App Store release
v1.0.1    # Bug fix release
v1.1.0    # New features release
v2.0.0    # Major architectural changes
```

### **Milestone Tags**
```bash
milestone/foundation-complete    # End of Phase 1
milestone/polish-complete        # End of Phase 2
milestone/launch-ready          # End of Phase 3
```

### **Beta Tags**
```bash
beta/v1.0.0-beta.1    # First beta release
beta/v1.0.0-beta.2    # Second beta release
beta/v1.0.0-rc.1      # Release candidate
```

## 🚨 Emergency Procedures

### **Hotfix Workflow**
```bash
# For critical production issues
git checkout main
git checkout -b fix/critical-crash-issue

# Fix the issue
git commit -m "fix(critical): resolve app crash on large batches

- Add null check for image processing
- Prevent memory overflow scenario
- Add error recovery mechanism"

# Merge to main and develop
git checkout main
git merge fix/critical-crash-issue
git tag v1.0.1

git checkout develop
git merge fix/critical-crash-issue
```

## 📈 Development Metrics Tracking

### **Branch Metrics to Track**
- Number of active branches (keep <5)
- Average branch lifespan (aim for <1 week)
- Refactor vs feature commit ratio
- Lines of code changed per commit
- Test coverage change per branch

### **Quality Metrics**
- Successful merges without issues
- Time to resolve merge conflicts
- Build failure rate per branch
- Code review feedback frequency

## 🛠️ Git Configuration

### **Recommended Git Setup**
```bash
# Set up commit message template
git config commit.template ~/.gitmessage

# Set up aliases for common operations
git config alias.co checkout
git config alias.br branch
git config alias.ci commit
git config alias.st status
git config alias.unstage 'reset HEAD --'
git config alias.last 'log -1 HEAD'

# Set up automatic rebase for cleaner history
git config pull.rebase true
```

### **Commit Message Template** (`~/.gitmessage`)
```
# <type>(<scope>): <subject>
#
# <body>
#
# <footer>

# Type should be one of:
# feat: A new feature
# fix: A bug fix
# refactor: Code refactoring (no functionality change)
# perf: Performance improvement
# test: Adding or updating tests
# docs: Documentation changes
# style: Code style changes (formatting, etc.)
```

## 📋 Daily Workflow Example

### **Starting New Work**
```bash
# Update local develop branch
git checkout develop
git pull origin develop

# Create appropriate branch type
git checkout -b refactor/error-handling  # or feature/new-feature

# Work and commit regularly
git add .
git commit -m "refactor(errors): implement centralized error handling"

# Push regularly to backup work
git push origin refactor/error-handling
```

### **Ending Work Session**
```bash
# Ensure work is saved
git add .
git commit -m "wip: progress on error handling implementation"
git push origin refactor/error-handling

# Create draft PR for tracking (GitHub)
gh pr create --draft --title "Refactor: Centralized Error Handling"
```

### **Completing Work**
```bash
# Final commit and testing
git add .
git commit -m "refactor(errors): complete centralized error handling system

- Implement app-wide error types and handling
- Add user-friendly error messages
- Create error recovery mechanisms
- Add comprehensive error logging"

# Push and mark PR ready for review
git push origin refactor/error-handling
gh pr ready  # Convert draft to ready
```

## 🎯 Success Metrics

### **Month 1 Goals**
- [ ] 20+ refactoring commits
- [ ] ContentView reduced from 1,109 to <200 lines
- [ ] Zero merge conflicts
- [ ] All branches merged within 1 week

### **Month 2 Goals**
- [ ] 15+ feature commits
- [ ] 5+ new features implemented
- [ ] Maintain test coverage >80%
- [ ] Clean git history with clear separation

### **Month 3 Goals**
- [ ] Release branch successfully created
- [ ] All branches merged to develop
- [ ] Clean main branch ready for App Store
- [ ] Complete git history documentation

---

## 📋 Quick Reference

### **Common Commands**
```bash
# Create feature branch
git checkout -b feature/feature-name

# Create refactor branch  
git checkout -b refactor/component-name

# Safe merge to develop
git checkout develop
git pull origin develop
git merge --no-ff feature/feature-name

# Tag a release
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

### **Branch Naming Cheatsheet**
- `feature/` - New functionality
- `refactor/` - Code quality improvements
- `fix/` - Bug fixes
- `perf/` - Performance improvements
- `test/` - Testing improvements
- `docs/` - Documentation updates
- `release/` - Release preparation

**Remember**: Keep it simple, separate concerns, and maintain quality. This strategy grows with your team while staying manageable for solo development.

---

**Document Approval**
- [ ] Developer Lead
- [ ] Project Manager
- [ ] Quality Assurance 